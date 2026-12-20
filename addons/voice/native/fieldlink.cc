#include <functional>
// Original Fieldlink Windows prototype. No TFAR, ACRE or YARD code is used.
#include <winsock2.h>
#include <ws2tcpip.h>
#include <windows.h>
#include <mmsystem.h>
#include <mmddk.h>
#include <mmdeviceapi.h>
#include <audioclient.h>
#include <audioclientactivationparams.h>
#include <tlhelp32.h>
#include <wrl/implements.h>
#include <exdisp.h>
#include <shlobj.h>
#include <shldisp.h>
#include <wrl/client.h>
#include <bcrypt.h>
#include <filesystem>
#include <fstream>
#include <cwctype>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>
#include <algorithm>
#include <array>
#include <atomic>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <deque>
#include <map>
#include <memory>
#include <mutex>
#include <sstream>
#include <set>
#include <stdexcept>
#include <string>
#include <thread>
#include <vector>
#include "radio_cues.hpp"
#include "../../main/native/save_store.hpp"
#include "../../main/native/portable_store.hpp"

namespace fieldlink {
using Clock = std::chrono::steady_clock;
using Bytes = std::vector<unsigned char>;
constexpr int sampleRate = 16000;
constexpr int samples = 320;
constexpr uint32_t magic = 0x314B4C46;
constexpr size_t maxPeers = 64;
constexpr uint64_t debugCaptureMs=5000,debugTotalMs=65000;
constexpr size_t debugFrames=debugCaptureMs/20;
static uint64_t now() { return std::chrono::duration_cast<std::chrono::milliseconds>(Clock::now().time_since_epoch()).count(); }
// Resolve only IPv4 UDP endpoints: existing relay sockets and wire format remain unchanged.
static in_addr resolveServerAddress(const std::string& host){
    in_addr address{};
    if(inet_pton(AF_INET,host.c_str(),&address)==1)return address;
    if(host.empty()||host.size()>253||host.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-")!=std::string::npos)
        throw std::runtime_error("Enter a server hostname or IPv4 address, without a URL or port");
    addrinfo hints{};hints.ai_family=AF_INET;hints.ai_socktype=SOCK_DGRAM;hints.ai_protocol=IPPROTO_UDP;
    addrinfo* result=nullptr;int status=getaddrinfo(host.c_str(),nullptr,&hints,&result);
    if(status!=0||!result)throw std::runtime_error("Server hostname could not resolve to IPv4; check DNS and the address");
    address=reinterpret_cast<sockaddr_in*>(result->ai_addr)->sin_addr;freeaddrinfo(result);return address;
}
static void check(NTSTATUS result) { if (result < 0) throw std::runtime_error("Windows crypto failure"); }
static void random(void* ptr, size_t size) { check(BCryptGenRandom(nullptr, static_cast<PUCHAR>(ptr), ULONG(size), BCRYPT_USE_SYSTEM_PREFERRED_RNG)); }
struct State {
    float x=0,y=0,z=0,dx=0,dy=1,dz=0,range=20,threshold=.015f,gain=1;
    bool active=false,microphone=true,hearing=true,proximityTransmit=true,radioTransmit=true;
    std::string vehicle="-"; int cabin=0; bool exposed=true;
    int intercomGroup=0;bool intercomConnected=true,intercomAll=false,intercomPhone=false;float intercomGain=1;
    uint64_t updated=0;
};
// Microphone activity only. Never inspect mixed game/music audio or received frames.
static bool mouthActivity(const State& s,bool online,bool speech,bool radioPtt,bool phone,bool diagnostic){
    return online&&s.active&&s.microphone&&speech&&!diagnostic&&
        (s.proximityTransmit||(s.radioTransmit&&(radioPtt||phone)));
}
static uint32_t vehicleToken(const State& s){uint32_t h=2166136261u;if(s.vehicle=="-")return 0;for(unsigned char c:s.vehicle){h^=c;h*=16777619u;}return h;}
struct CabinPath {bool blocked=false,intercom=false,shared=false;float loss=0;};
static CabinPath vehiclePath(const State& a,const State& b){
    if(a.vehicle!="-"&&a.vehicle==b.vehicle){
        bool link=a.cabin>=2&&b.cabin>=2&&a.intercomConnected&&b.intercomConnected&&
            (a.intercomGroup==b.intercomGroup||a.intercomAll||b.intercomGroup==2);
        // A handset is outside the hull, not an ordinary passenger in the cabin.
        if(!link&&(a.intercomPhone||b.intercomPhone))return {true,false,false,0};
        return {false,link,true,0};
    }
    if(a.cabin==3||b.cabin==3||(a.cabin==2&&!a.exposed)||(b.cabin==2&&!b.exposed))return {true,false,false,0};
    float d=std::sqrt((a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y)+(a.z-b.z)*(a.z-b.z));
    return {false,false,false,((a.cabin==1&&!a.exposed)+(b.cabin==1&&!b.exposed))*std::clamp((d-1.5f)/1.5f,0.f,1.f)};
}
// Receive-only curator state. Authoritative body State is never replaced.
struct ZeusListening {
    int mode=0; State camera,secondary; bool hasSecondary=false;
    uint32_t monitorPeer=0;std::string monitorVehicle="-";uint64_t updated=0;
    bool active(uint64_t time)const{return mode>0&&time-updated<1000;}
    State at(int index,const State& body,uint64_t time)const{
        if(!active(time)||index==0)return body;
        return index==2&&hasSecondary?secondary:camera;
    }
};
static uint32_t monitorToken(const ZeusListening& z){State s;s.vehicle=z.monitorVehicle;return z.monitorPeer?z.monitorPeer:vehicleToken(s);}
struct RouteHint {std::array<float,2> strength{0,0},volume{1,1};int preferred=0;uint64_t updated=0,sent=0;};
static float acousticGain(float d,float range,float strength);
struct ListeningPath {bool audible=false;int index=0;State state;CabinPath cabin;};
static ListeningPath chooseListening(const State& emitter,float range,const State& body,const ZeusListening& z,uint64_t time,const RouteHint* hint=nullptr){
    ListeningPath best;float score=-1;
    auto consider=[&](int index,const State& listener){
        auto cabin=vehiclePath(emitter,listener);if(cabin.blocked)return;
        float d=std::sqrt((emitter.x-listener.x)*(emitter.x-listener.x)+(emitter.y-listener.y)*(emitter.y-listener.y)+(emitter.z-listener.z)*(emitter.z-listener.z));
        if(!cabin.intercom&&d>=range)return;
        float quality=cabin.intercom?2.f:(1.f-d/std::max(1.f,range))*std::pow(.3f,cabin.loss);
        if(!cabin.intercom&&index>0&&hint&&time-hint->updated<2000){quality=acousticGain(d,range,std::max(cabin.loss,hint->strength[index-1]))*hint->volume[index-1]*std::pow(.3f,cabin.loss);if(index==hint->preferred)quality*=1.15f;}
        if(quality>score){score=quality;best={true,index,listener,cabin};}
    };
    if(z.active(time)){consider(1,z.camera);if(z.hasSecondary)consider(2,z.secondary);}
    else if(body.active&&body.hearing)consider(0,body);
    return best;
}
#include "jamming.hpp"
struct RadioState {
    float nominalRange=5000;
    int primaryEar=0,additionalEar=0;bool speaker=false;
    bool voiceEffects=true;
    int primary=1110,primaryCode=-1,additional=1111,additionalCode=-1,transmit=0;
    float volume=.7f;
    bool active=false;
    uint64_t updated=0;
};
static bool radioMatch(const RadioState& sender,const RadioState& receiver,int slot){
    if(!sender.active||!receiver.active||slot<1||slot>2)return false;
    int channel=slot==1?sender.primary:sender.additional;
    int code=slot==1?sender.primaryCode:sender.additionalCode;
    return (channel==receiver.primary&&code==receiver.primaryCode)||(channel==receiver.additional&&code==receiver.additionalCode);
}
#include "radio_scan.hpp"
struct Frame {
    uint64_t audioSequence=0;
    float x=0,y=0,z=0,range=0;
    std::array<int16_t,samples> pcm{};
    int channel=0,code=-1,radioIndex=0,slot=1;uint32_t emitter=0;
    float cabinLoss=0;int clearCabin=0;uint32_t vehicle=0;
};
static bool receiveIntercom(const State& listener,const Frame& f){
    return listener.cabin>=2&&listener.intercomConnected&&vehicleToken(listener)==f.vehicle&&
        (f.emitter==2||listener.intercomGroup==2||f.emitter==uint32_t(listener.intercomGroup));
}
// Fixed-width Windows-to-Windows prototype wire format; header is authenticated.
struct Header { uint32_t magicValue=magic,version=5,id=0,type=0; uint64_t sequence=0; };
static_assert(sizeof(Header)==24 && sizeof(Frame)==696);
class Key {
    BCRYPT_ALG_HANDLE alg=nullptr;
    BCRYPT_KEY_HANDLE key=nullptr;
public:
    explicit Key(const std::array<unsigned char,32>& raw) {
        check(BCryptOpenAlgorithmProvider(&alg,BCRYPT_AES_ALGORITHM,nullptr,0));
        try {
            check(BCryptSetProperty(alg,BCRYPT_CHAINING_MODE,reinterpret_cast<PUCHAR>(const_cast<wchar_t*>(BCRYPT_CHAIN_MODE_GCM)),sizeof(BCRYPT_CHAIN_MODE_GCM),0));
            check(BCryptGenerateSymmetricKey(alg,&key,nullptr,0,const_cast<PUCHAR>(raw.data()),ULONG(raw.size()),0));
        } catch (...) { BCryptCloseAlgorithmProvider(alg,0); throw; }
    }
    ~Key() { if(key) BCryptDestroyKey(key); if(alg) BCryptCloseAlgorithmProvider(alg,0); }
    Key(const Key&)=delete;
    Bytes seal(Header header,const Frame& frame) {
        Bytes wire(sizeof(Header)+12+16+sizeof(Frame));
        memcpy(wire.data(),&header,sizeof(header));
        auto nonce=wire.data()+sizeof(Header); random(nonce,12);
        auto tag=nonce+12; auto ciphertext=tag+16;
        BCRYPT_AUTHENTICATED_CIPHER_MODE_INFO info;
        BCRYPT_INIT_AUTH_MODE_INFO(info);
        info.pbNonce=nonce; info.cbNonce=12; info.pbTag=tag; info.cbTag=16;
        info.pbAuthData=wire.data(); info.cbAuthData=sizeof(Header);
        ULONG written=0;
        check(BCryptEncrypt(key,reinterpret_cast<PUCHAR>(const_cast<Frame*>(&frame)),sizeof(frame),&info,nullptr,0,ciphertext,sizeof(frame),&written,0));
        return wire;
    }
    bool open(Bytes& wire,Header& header,Frame& frame) {
        if(wire.size()!=sizeof(Header)+12+16+sizeof(Frame)) return false;
        memcpy(&header,wire.data(),sizeof(header));
        if(header.magicValue!=magic || header.version!=5 || header.type>14) return false;
        BCRYPT_AUTHENTICATED_CIPHER_MODE_INFO info;
        BCRYPT_INIT_AUTH_MODE_INFO(info);
        info.pbNonce=wire.data()+sizeof(Header); info.cbNonce=12;
        info.pbTag=info.pbNonce+12; info.cbTag=16;
        info.pbAuthData=wire.data(); info.cbAuthData=sizeof(Header);
        ULONG written=0;
        return BCryptDecrypt(key,info.pbTag+16,sizeof(Frame),&info,nullptr,0,reinterpret_cast<PUCHAR>(&frame),sizeof(frame),&written,0)>=0 && written==sizeof(frame);
    }
};
static std::string hex(const std::array<unsigned char,32>& raw) {
    const char* digits="0123456789abcdef"; std::string result;
    for(auto b:raw) {result+=digits[b>>4]; result+=digits[b&15];} return result;
}
static std::array<unsigned char,32> unhex(const std::string& text) {
    if(text.size()!=64) throw std::runtime_error("Invalid session key");
    std::array<unsigned char,32> result{};
    for(size_t i=0;i<64;i++) {
        auto p=std::string("0123456789abcdef").find(text[i]);
        if(p==std::string::npos) throw std::runtime_error("Invalid session key");
        result[i/2]=static_cast<unsigned char>((result[i/2]<<4)|p);
    } return result;
}
static SOCKET socketAt(uint16_t port) {
    SOCKET s=socket(AF_INET,SOCK_DGRAM,IPPROTO_UDP);
    if(s==INVALID_SOCKET) throw std::runtime_error("UDP socket failed");
    sockaddr_in a{}; a.sin_family=AF_INET; a.sin_port=htons(port); a.sin_addr.s_addr=INADDR_ANY;
    if(bind(s,reinterpret_cast<sockaddr*>(&a),sizeof(a))!=0) {closesocket(s); throw std::runtime_error("UDP bind failed; port may be in use");}
    u_long nonblocking=1;
    if(ioctlsocket(s,FIONBIO,&nonblocking)!=0) {closesocket(s); throw std::runtime_error("UDP mode failed");}
    return s;
}
static bool receive(SOCKET s,Bytes& wire,sockaddr_in& from) {
    wire.resize(1200); int len=sizeof(from);
    int got=recvfrom(s,reinterpret_cast<char*>(wire.data()),int(wire.size()),0,reinterpret_cast<sockaddr*>(&from),&len);
    if(got<=0) return false;
    wire.resize(got); return true;
}
static void send(SOCKET s,const sockaddr_in& to,const Bytes& bytes) {
    sendto(s,reinterpret_cast<const char*>(bytes.data()),int(bytes.size()),0,reinterpret_cast<const sockaddr*>(&to),sizeof(to));
}
static float distance(const State& a,const Frame& b) {return std::sqrt((a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y)+(a.z-b.z)*(a.z-b.z));}
static float radioQuality(float distanceMetres,float penalty,float range){return std::clamp((1.f-(distanceMetres+penalty)/range)/.35f,0.f,1.f);}
// Direct-radio path easing follows elapsed time, never the number of receiving streams.
struct RadioPath {
    float penalty=0,target=0,highPenalty=0,highTarget=0;uint64_t updated=0,evaluated=0;
    // Geometry is shared across simultaneous slots. Channel units are tenths of MHz.
    static float blend(int channel){return std::clamp(std::log(std::clamp(channel/10.f,30.f,512.f)/30.f)/std::log(512.f/30.f),0.f,1.f);}
    float targetAt(int channel)const{return target+(highTarget-target)*blend(channel);}
    float sample(uint64_t time,int channel=300){
        float seconds=time>=evaluated?float(time-evaluated)/1000.f:0.f;
        penalty+=(target-penalty)*(1.f-std::exp(-seconds/.35f));
        highPenalty+=(highTarget-highPenalty)*(1.f-std::exp(-seconds/.35f));
        evaluated=time;return penalty+(highPenalty-penalty)*blend(channel);
    }
    void update(float value,uint64_t time,float high=-1){
        if(high<0)high=value;
        if(!updated||time-updated>3000){penalty=value;highPenalty=high;evaluated=time;}
        else sample(time);
        target=value;highTarget=high;updated=time;
    }
};
static uint32_t signalHash(uint32_t value){value^=value>>16;value*=0x7feb352du;value^=value>>15;value*=0x846ca68bu;return value^(value>>16);}
static float degradeRadio(Frame& frame,float quality,uint32_t seed){
    if(quality>=.999f)return 1;
    float weakness=1.f-quality;
    bool dropout=(signalHash(seed^uint32_t(frame.audioSequence/10))%10000)/10000.f<std::pow(weakness,3.f)*.8f;
    float gain=dropout?0.f:(.45f+.55f*quality);
    uint32_t noise=signalHash(seed^uint32_t(frame.audioSequence));
    for(auto& sample:frame.pcm){noise=1664525u*noise+1013904223u;float hiss=(float(noise>>16)/32767.5f-1.f)*1500.f*weakness;sample=int16_t(std::clamp(float(sample)*gain+hiss,-32767.f,32767.f));}
    return gain;
}
static std::pair<float,float> gains(const State& listener,const Frame& speaker) {
    float d=distance(listener,speaker);
    if(!listener.active || speaker.range<=0 || d>=speaker.range) return {0.f,0.f};
    float forward=std::hypot(listener.dx,listener.dy);
    float pan=d>.01f && forward>.01f ? ((speaker.x-listener.x)*listener.dy-(speaker.y-listener.y)*listener.dx)/(d*forward) : 0;
    pan=std::clamp(pan,-1.f,1.f);
    float gain=std::pow(std::max(0.f,1.f-d/speaker.range),1.5f)*listener.gain;
    return {gain*std::sqrt((1-pan)*.5f),gain*std::sqrt((1+pan)*.5f)};
}
// Matches the game-side AI range model. A barrier also removes high frequencies.
static float obstructionRange(float strength){return std::max(.08f,std::pow(.3f,std::clamp(strength,0.f,3.f)));}
// A reduced clear-speech region plus faint transmission, both continuous in distance.
// Geometry never creates an additional hard cutoff inside the selected voice range.
static float acousticGain(float d,float range,float strength){
    if(range<=0||d>=range)return 0;
    strength=std::clamp(strength,0.f,3.f);
    float direct=std::pow(std::max(0.f,1.f-d/(range*obstructionRange(strength))),1.5f);
    float transmission=.35f/(1.f+.5f*strength)*std::pow(std::max(0.f,1.f-d/range),2.f);
    return std::max(direct,transmission);
}
// Original narrow-band handset processing, independent of proximity acoustics.
struct RadioBand {
    float b0,b1,b2,a1,a2,z1=0,z2=0;
    RadioBand(float frequency,float q,int kind){
        float w=6.283185307f*frequency/sampleRate,c=std::cos(w),alpha=std::sin(w)/(2*q),a0=1+alpha;
        if(kind==0){b0=(1-c)/2;b1=1-c;b2=b0;}
        else if(kind==1){b0=(1+c)/2;b1=-(1+c);b2=b0;}
        else {b0=alpha;b1=0;b2=-alpha;}
        b0/=a0;b1/=a0;b2/=a0;a1=-2*c/a0;a2=(1-alpha)/a0;
    }
    float process(float input){float out=b0*input+z1;z1=b1*input-a1*out+z2;z2=b2*input-a2*out;return out;}
};
struct RadioFilter {
    RadioBand high{280,.707f,1},presence{620,.85f,2},low{1850,.707f,0};
    RadioBand hissBand{2400,.7f,0};
    uint32_t hissSeed=0x713eb15u;
    float hissLevel=0;
    float envelope=0,wet=1;
    float process(float input){
        float band=high.process(input);
        band+=1.1f*presence.process(band);
        float magnitude=std::abs(band);
        envelope+=(magnitude-envelope)*(magnitude>envelope?.012f:.0006f);
        float gain=std::clamp(std::pow(3000.f/(envelope+600.f),.55f),.45f,2.5f);
        // Saturation precedes the output bandwidth limit, retaining intelligible mids.
        float driven=10500.f*std::tanh(band*gain/4500.f);
        return std::clamp(low.process(driven),-14000.f,14000.f);
    }
    void mix(const Frame& frame,float volume,std::array<float,samples*2>& sum,bool effects=true,int ear=0,float background=0){
        for(int i=0;i<samples;i++){
            float dry=float(frame.pcm[i]),processed=process(dry);
            wet+=std::clamp((effects?1.f:0.f)-wet,-.00625f,.00625f);
            hissLevel+=std::clamp(background-hissLevel,-.001f,.001f);
            hissSeed=1664525u*hissSeed+1013904223u;
            float hiss=hissBand.process((float(hissSeed>>16)/32767.5f-1.f)*300.f)*hissLevel;
            float v=(dry+(processed-dry)*wet+hiss)*volume*.70710678f;
            sum[i*2]+=ear==2?0:v;sum[i*2+1]+=ear==1?0:v;
        }
    }
};
#include "intel_audio.hpp"
struct IntercomFilter {
    RadioBand high{250,.707f,1},low{3300,.707f,0};
    void mix(const Frame& f,std::array<float,samples*2>& sum,float gain=1){
        for(int i=0;i<samples;i++){float v=gain*low.process(12000.f*std::tanh(high.process(float(f.pcm[i]))/10000.f))*.70710678f;sum[i*2]+=v;sum[i*2+1]+=v;}
    }
};
// Approved ascending/descending connection melodies, synthesized at output rate.
struct ConnectionCue {
    bool ready=false,ascending=false;
    int position=-1;
    void update(bool value){if(value!=ready){ready=value;ascending=value;position=0;}}
    bool pending()const{return position>=0;}
    void mix(std::array<float,samples*2>& sum){
        const float starts[]={.02f,.14f,.26f},lengths[]={.085f,.085f,.13f};
        const float up[]={740,990,1320},down[]={1320,990,660};
        for(int i=0;i<samples&&position>=0;i++){
            float t=float(position)/sampleRate,v=0;
            for(int n=0;n<3;n++){
                float u=t-starts[n];if(u<0||u>=lengths[n])continue;
                float env=std::min({1.f,u/.004f,(lengths[n]-u)/.008f});
                float amplitude=ascending?(n==2?.14f:.15f):(n==0?.14f:.15f);
                float phase=6.283185307f*(ascending?up[n]:down[n])*u;
                v+=32767.f*amplitude*env*(std::sin(phase)+.12f*std::sin(2*phase));
            }
            sum[i*2]+=v;sum[i*2+1]+=v;
            if(++position>=sampleRate*48/100)position=-1;
        }
    }
};
struct RadioCues {
    struct Cue {const int16_t* data;size_t length;size_t position=0;int ear=0;float gain=1;};
    std::deque<Cue> pending;
    void push(bool start,bool remote=false,int ear=0,float gain=1,bool longRange=false){
        if(pending.size()>=8)return;
        auto append=[&](const auto& clip){pending.push_back({clip.data(),clip.size(),0,ear,gain});};
        if(longRange){
            if(remote){if(start)append(radio_cues::longReceiverStart);else append(radio_cues::longReceiverEnd);}
            else {if(start)append(radio_cues::longSenderStart);else append(radio_cues::longSenderEnd);}
        } else if(remote){if(start)append(radio_cues::receiverStart);else append(radio_cues::receiverEnd);}
        else {if(start)append(radio_cues::senderStart);else append(radio_cues::senderEnd);}
    }
    void mix(float volume,std::array<float,samples*2>& sum){
        for(int i=0;i<samples&&!pending.empty();i++){
            auto& cue=pending.front();
            float v=float(cue.data[cue.position])*volume*cue.gain;
            sum[i*2]+=cue.ear==2?0:v;sum[i*2+1]+=cue.ear==1?0:v;
            if(++cue.position>=cue.length)pending.pop_front();
        }
    }
};
struct AcousticFilter {
    float strength=0,muffling=0,volume=1,low1=0,low2=0,left=0,right=0;
    bool initialized=false;
    void mix(const State& listener,const Frame& source,float target,std::array<float,samples*2>& sum,float targetMuffling=-1,float targetVolume=-1){
        target=std::clamp(target,0.f,3.f);
        if(targetMuffling<0)targetMuffling=target;
        if(targetVolume<0)targetVolume=std::pow(.8f,target);
        if(!initialized){strength=target;muffling=targetMuffling;volume=targetVolume;initialized=true;}
        strength+=(target-strength)*.08f;
        muffling+=(targetMuffling-muffling)*.08f;volume+=(targetVolume-volume)*.08f;
        auto [nextLeft,nextRight]=gains(listener,source);
        float d=distance(listener,source);
        float clear=source.range>0?std::pow(std::max(0.f,1.f-d/source.range),1.5f):0;
        float attenuation=clear>0?acousticGain(d,source.range,strength)/clear:0;
        nextLeft*=attenuation;nextRight*=attenuation;
        nextLeft*=volume;nextRight*=volume;
        float cutoff=std::max(550.f,1800.f/std::max(1.f,muffling));
        float alpha=1.f-std::exp(-6.283185307f*cutoff/sampleRate);
        float wet=std::min(1.f,muffling);
        for(int i=0;i<samples;i++){
            float input=float(source.pcm[i]);low1+=alpha*(input-low1);low2+=alpha*(low1-low2);
            float output=input+(low2-input)*wet;
            float t=float(i+1)/samples;
            sum[i*2]+=output*(left+(nextLeft-left)*t);
            sum[i*2+1]+=output*(right+(nextRight-right)*t);
        }
        left=nextLeft;right=nextRight;
    }
};
#include "../../speaker/native/music_codec.hpp"
// The sample clock, not packet arrival time, determines each recording slot.
struct ClipBuffer {
    uint64_t firstSequence=0;
    std::array<Frame,debugFrames> frames{};
    void insert(const Frame& frame){
        if(!frame.audioSequence)return;
        if(!firstSequence)firstSequence=frame.audioSequence;
        auto slot=frame.audioSequence-firstSequence;
        if(slot<frames.size())frames[slot]=frame;
    }
};
struct MediaClock {
    uint64_t next=0;
    std::vector<uint64_t> due(uint64_t elapsed){
        std::vector<uint64_t> ticks;
        if(elapsed>next*20+180)next=elapsed/20;
        while(next*20<=elapsed&&ticks.size()<8)ticks.push_back(next++);
        return ticks;
    }
};
class Relay {
    bool musicOnly=false;
    struct DebugClip {
        State source; uint64_t start=0;
        RadioState radio; int radioSlot=0,radioIndex=0;
        ClipBuffer recording;MediaClock playback;
    };
    struct Peer {
        ZeusListening listening;std::map<uint64_t,uint64_t> heardRadio;std::map<uint32_t,RouteHint> routeHints;
        bool fieldReceiver=false,fieldSpeaker=false;std::array<uint32_t,2> fieldRadios{};uint32_t handset=0,transmitter=0;uint64_t fieldBindingUpdated=0,transmitterUntil=0;
        bool vehicleReceiver=false,mountedSpeaker=false;uint32_t mountedStation=0;
        uint32_t phonePartner=0;uint64_t phoneUpdated=0;
        std::shared_ptr<Key> key; sockaddr_in endpoint{}; State state; RadioState radio,longRadio; RadioScanner scanner;
        uint64_t sequence=0,last=0,window=0; unsigned packets=0;
        uint64_t lastRadio=0;int lastRadioSlot=0,lastRadioIndex=0;
        uint64_t speakerHeard=0;float speakerVolume=0;
        RadioState& at(int index){return index?longRadio:radio;}
        std::shared_ptr<DebugClip> debug;
    };
    struct MusicGrant {uint32_t owner=0;State position;float volume=1,opening=0;int eq=0;bool builtIn=false,outside=false;uint64_t updated=0,last=0,heard=0;double credit=10;};
    std::map<uint32_t,MusicGrant> music;
    struct StationTune {uint32_t station=0;float quality=0;uint64_t updated=0;};
    std::map<uint32_t,StationTune> stationTunes;
    struct StationMic {uint32_t station=0;uint64_t updated=0;};
    std::map<uint32_t,StationMic> stationMics;
    std::deque<std::pair<uint32_t,Frame>> stationSpeech;
    SOCKET sock=INVALID_SOCKET;
    std::atomic<bool> running{false};
    std::thread worker;
    std::mutex mutex;
    std::map<uint32_t,Peer> peers;
    uint64_t outgoing=0;
    using Path=RadioPath;
    std::map<uint64_t,Path> paths;
    std::map<uint32_t,State> towers;
    std::map<uint32_t,Jammer> jammers;
    int jammingMode=1;float jammingStrength=1;size_t jammingCursor=0;
    std::map<uint64_t,JammingPath> jammingPaths;
    std::map<uint64_t,JammingEnvelope> jammingEnvelopes;
    float interference(uint32_t receiver,const State& b,int channel,float signal,uint64_t time){
        float pressure=0;bool applicable=false;
        for(const auto& [id,j]:jammers){
            if(time-j.updated>=3000||channel<j.low||channel>j.high)continue;
            applicable=true;float shield=0;
            auto path=jammingPaths.find(pathKey(id,receiver));
            if(jammingMode==1&&path!=jammingPaths.end()&&time-path->second.updated<6000){
                auto& p=path->second;
                if(std::hypot(std::hypot(p.from[0]-j.x,p.from[1]-j.y),p.from[2]-j.z)<3&&
                   std::hypot(std::hypot(p.to[0]-b.x,p.to[1]-b.y),p.to[2]-b.z)<3)shield=p.at(channel);
            }
            float amount=jammerPressure(j,b.x,b.y,b.z,channel,jammingMode==1,shield)*jammingStrength;
            pressure=jammingMode==1?std::min(8.f,pressure+amount):std::max(pressure,amount);
        }
        auto key=pathKey(receiver,uint32_t(channel));
        if(!applicable||jammingStrength==0){jammingEnvelopes.erase(key);return signal;}
        if(jammingEnvelopes.size()>4096)jammingEnvelopes.erase(jammingEnvelopes.begin());
        return jammedQuality(signal,jammingEnvelopes[key].sample(pressure,time),jammingMode==1);
    }
    bool towersEnabled=false;
    struct RouteCache {float range=0,quality=0;uint64_t updated=0;int channel=0;};
    std::map<uint64_t,RouteCache> towerRoutes;
    float towerRange=2000.f;
    bool towerCleanAudio=true;
    std::string towerPolicySignature;
    int propagationMode=1;
    float radioRange=5000;
    std::string policySignature;
    size_t pathCursor=0;
    std::map<std::array<uint32_t,4>,uint32_t> speakerStreams;uint32_t nextSpeakerStream=1;
    static uint64_t pathKey(uint32_t sender,uint32_t receiver){return (uint64_t(sender)<<32)|receiver;}
    float effectiveRange(const RadioState& radio)const{return radio.nominalRange*(radioRange/5000.f);}
    static float separation(const State& a,const State& b){return std::sqrt((a.x-b.x)*(a.x-b.x)+(a.y-b.y)*(a.y-b.y)+(a.z-b.z)*(a.z-b.z));}
    static float horizontalSeparation(const State& a,const State& b){return std::hypot(a.x-b.x,a.y-b.y);}
    float towerLeg(uint32_t from,uint32_t to,const State& a,const State& b,float range,uint64_t time,int channel,bool listener=false){
        // Tower footprints follow the horizontal debug circles; terrain still uses the 3D path.
        const bool towerTransmitter=towers.count(from)!=0;
        float metres=towerTransmitter?horizontalSeparation(a,b):separation(a,b);
        if(listener?metres>=range+500.f:(towerTransmitter?metres>range:metres>=range))return 0;
        auto p=paths.find(pathKey(from,to));
        auto lifetime=towers.count(from)&&towers.count(to)?15000u:3000u;
        if(p==paths.end()||time-p->second.updated>lifetime)return 0;
        if(listener)return interference(to,b,channel,std::clamp(1.f-(metres+p->second.targetAt(channel)-range)/500.f,0.f,1.f),time);
        // Tower hops have no distance fade inside their radius. Environmental loss can still break a hop.
        if(towerTransmitter)return interference(to,b,channel,std::clamp(1.f-p->second.targetAt(channel)/std::max(1.f,range-metres),0.f,1.f),time);
        return interference(to,b,channel,radioQuality(metres,p->second.targetAt(channel),range),time);
    }
    float towerSignal(uint32_t sender,uint32_t receiver,float range,uint64_t time,int channel){
        if(!towersEnabled||towerRange<=0||towers.empty())return 0;
        auto source=peers.find(sender&0x7fffffffu),target=peers.find(receiver);
        if(source==peers.end()||target==peers.end())return 0;
        auto routeKey=pathKey(sender,receiver);
        auto cached=towerRoutes.find(routeKey);
        if(cached!=towerRoutes.end()&&cached->second.range==range&&cached->second.channel==channel&&time-cached->second.updated<250)return cached->second.quality;
        const State& from=(sender&0x80000000u)&&source->second.debug?source->second.debug->source:source->second.state;
        std::vector<uint32_t> ids;for(auto& [id,tower]:towers)if(tower.active&&time-tower.updated<5000)ids.push_back(id);
        std::vector<float> quality(ids.size());std::vector<bool> visited(ids.size(),false);
        for(size_t i=0;i<ids.size();i++){float q=towerLeg(sender,ids[i],from,towers.at(ids[i]),range,time,channel);quality[i]=towerCleanAudio&&q>.01f?1.f:q;}
        // Widest directed path. Clean mode regenerates only successfully received hops.
        // Each tower is visited once, so cycles cannot duplicate packets or loop forever.
        for(size_t step=0;step<ids.size();step++){
            size_t best=ids.size();float strongest=.01f;
            for(size_t i=0;i<ids.size();i++)if(!visited[i]&&quality[i]>strongest){best=i;strongest=quality[i];}
            if(best==ids.size())break;visited[best]=true;
            for(size_t i=0;i<ids.size();i++)if(!visited[i]){
                float hop=towerLeg(ids[best],ids[i],towers.at(ids[best]),towers.at(ids[i]),towerRange,time,channel);
                if(towerCleanAudio&&hop>.01f)hop=1.f;
                quality[i]=std::max(quality[i],std::min(strongest,hop));
            }
        }
        float result=0;
        for(size_t i=0;i<ids.size();i++)result=std::max(result,std::min(quality[i],towerLeg(ids[i],receiver,towers.at(ids[i]),target->second.state,towerRange,time,channel,true)));
        towerRoutes[routeKey]={range,result,time,channel};return result;
    }
    float signal(uint32_t sender,uint32_t receiver,float metres,uint64_t time,float range,int channel){
        auto source=peers.find(sender&0x7fffffffu),target=peers.find(receiver);
        if(source==peers.end()||target==peers.end())return 0;
        if(propagationMode==0)return std::max(interference(receiver,target->second.state,channel,radioQuality(metres,0,range),time),towerSignal(sender,receiver,range,time,channel));
        float direct=0;auto it=paths.find(pathKey(sender,receiver));
        if(it!=paths.end()&&time-it->second.updated<=3000){
            auto& path=it->second;
            direct=radioQuality(metres,path.sample(time,channel),range);
        }
        return std::max(interference(receiver,target->second.state,channel,direct,time),towerSignal(sender,receiver,range,time,channel));
    }
public:
    void jammingPolicy(int mode,float strength){
        if(mode<0||mode>1||!std::isfinite(strength)||strength<0||strength>2)throw std::runtime_error("Invalid jamming policy");
        std::lock_guard lock(mutex);
        if(mode!=jammingMode||strength!=jammingStrength){jammingMode=mode;jammingStrength=strength;jammingPaths.clear();jammingEnvelopes.clear();towerRoutes.clear();}
    }
    std::string requestedJammingPaths(){
        std::lock_guard lock(mutex);auto time=now();
        for(auto it=jammingPaths.begin();it!=jammingPaths.end();)if(time-it->second.updated>15000)it=jammingPaths.erase(it);else ++it;
        for(auto it=jammingEnvelopes.begin();it!=jammingEnvelopes.end();)if(time-it->second.updated>5000)it=jammingEnvelopes.erase(it);else ++it;
        if(jammingMode==0||jammingStrength==0)return "[]";
        struct Request{uint32_t jammer,receiver;Jammer j;State r;};std::vector<Request> requests;
        auto add=[&](uint32_t id,const Jammer& j,uint32_t receiver,const State& r){
            if(!r.active||time-r.updated>1500||std::hypot(std::hypot(j.x-r.x,j.y-r.y),j.z-r.z)>=j.range)return;
            auto cached=jammingPaths.find(pathKey(id,receiver));
            if(cached!=jammingPaths.end()){
                auto& p=cached->second;
                if(time-p.updated<2000&&std::hypot(std::hypot(p.from[0]-j.x,p.from[1]-j.y),p.from[2]-j.z)<3&&std::hypot(std::hypot(p.to[0]-r.x,p.to[1]-r.y),p.to[2]-r.z)<3)return;
            }
            requests.push_back({id,receiver,j,r});
        };
        for(auto& [id,j]:jammers)if(time-j.updated<3000){
            for(auto& [receiver,p]:peers)if(p.state.hearing&&(p.radio.active||p.longRadio.active))add(id,j,receiver,p.state);
            if(towersEnabled)for(auto& [receiver,r]:towers)add(id,j,receiver,r);
        }
        std::ostringstream out;out<<'[';size_t count=std::min(size_t(4),requests.size());
        for(size_t i=0;i<count;i++){
            auto& q=requests[(jammingCursor+i)%requests.size()];if(i)out<<',';
            out<<"["<<q.jammer<<",\""<<q.receiver<<"\",["<<q.j.x<<','<<q.j.y<<','<<q.j.z<<"],["<<q.r.x<<','<<q.r.y<<','<<q.r.z<<"]]";
        }
        jammingCursor+=count;out<<']';return out.str();
    }
    void jammingPath(uint32_t jammer,uint32_t receiver,const JammingPath& path){
        for(float v:path.from)if(!std::isfinite(v))throw std::runtime_error("Invalid jammer position");
        for(float v:path.to)if(!std::isfinite(v))throw std::runtime_error("Invalid receiver position");
        if(!std::isfinite(path.low)||!std::isfinite(path.high)||path.low<0||path.high<0||path.low>100000||path.high>100000)throw std::runtime_error("Invalid jammer shielding");
        std::lock_guard lock(mutex);
        if(!jammers.count(jammer)||(!peers.count(receiver)&&!towers.count(receiver)))return;
        if(jammingPaths.size()>=4096)jammingPaths.erase(jammingPaths.begin());
        jammingPaths[pathKey(jammer,receiver)]=path;towerRoutes.clear();
    }
    void jammer(uint32_t id,const Jammer& j){std::lock_guard lock(mutex);if(j.warmup<=0)jammers.erase(id);else jammers[id]=j;towerRoutes.clear();}
    ~Relay(){stop();}
    explicit Relay(bool music=false):musicOnly(music){}
    void start(uint16_t port) {stop(); sock=socketAt(port); running=true; worker=std::thread([this]{loop();});}
    void stop() {running=false; if(worker.joinable())worker.join(); if(sock!=INVALID_SOCKET)closesocket(sock); sock=INVALID_SOCKET; std::lock_guard lock(mutex); peers.clear();music.clear();stationTunes.clear();stationMics.clear();stationSpeech.clear();paths.clear();towers.clear();jammers.clear();jammingPaths.clear();jammingEnvelopes.clear();jammingCursor=0;towerRoutes.clear();towersEnabled=false;towerCleanAudio=true;towerRange=2000.f;towerPolicySignature.clear();pathCursor=0;speakerStreams.clear();nextSpeakerStream=1;}
    void model(int mode,float range,const std::string& signature=""){
        if((mode!=0&&mode!=1)||!std::isfinite(range)||range<500||range>20000)throw std::runtime_error("Invalid radio propagation model");
        std::lock_guard lock(mutex);
        if(mode!=propagationMode||range!=radioRange||signature!=policySignature){paths.clear();towerRoutes.clear();propagationMode=mode;radioRange=range;policySignature=signature;}
    }
    void towerPolicy(bool enabled,bool clean,float range,const std::string& signature=""){
        if(!std::isfinite(range)||range<0||range>8000)throw std::runtime_error("Invalid tower range");
        std::lock_guard lock(mutex);enabled=enabled&&range>0;
        if(signature!=towerPolicySignature){paths.clear();towerRoutes.clear();towerPolicySignature=signature;}
        if(towersEnabled!=enabled||towerCleanAudio!=clean||towerRange!=range){towersEnabled=enabled;towerCleanAudio=clean;towerRange=range;towerRoutes.clear();}
    }
    void tower(uint32_t id,const State& state){
        if(id<10000000||id>=16000000||!std::isfinite(state.x)||!std::isfinite(state.y)||!std::isfinite(state.z))throw std::runtime_error("Invalid relay tower");
        std::lock_guard lock(mutex);
        if(!state.active){
            towers.erase(id);towerRoutes.clear();
            for(auto it=paths.begin();it!=paths.end();)if(uint32_t(it->first>>32)==id||uint32_t(it->first)==id)it=paths.erase(it);else ++it;
            return;
        }
        auto old=towers.find(id);
        if(old==towers.end()||separation(old->second,state)>.1f){
            towerRoutes.clear();
            for(auto it=paths.begin();it!=paths.end();)if(uint32_t(it->first>>32)==id||uint32_t(it->first)==id)it=paths.erase(it);else ++it;
        }
        towers[id]=state;
    }
    void path(uint32_t sender,uint32_t receiver,float penalty,float high=-1){
        if(high==-1)high=penalty;
        if(!std::isfinite(high)||high<0||high>100000)throw std::runtime_error("Invalid high-frequency radio path loss");
        if(!std::isfinite(penalty)||penalty<0||penalty>100000)throw std::runtime_error("Invalid radio path loss");
        std::lock_guard lock(mutex);
        if((!peers.count(sender&0x7fffffffu)&&!towers.count(sender))||(!peers.count(receiver)&&!towers.count(receiver)))return;
        towerRoutes.clear();
        paths[pathKey(sender,receiver)].update(penalty,now(),high);
    }
    std::string requestedPaths(){
        std::lock_guard lock(mutex);auto time=now();
        if(propagationMode==0&&!towersEnabled)return "[]";
        struct Request {uint32_t sender,receiver;State from,to;};std::vector<Request> candidates;std::set<uint64_t> added;
        auto add=[&](uint32_t sender,uint32_t receiver,const State& from,const State& to,float range){
            auto it=paths.find(pathKey(sender,receiver));
            auto refresh=towers.count(sender)&&towers.count(receiver)?10000u:1000u;
            if(it!=paths.end()&&time-it->second.updated<refresh)return;
            Frame position;position.x=from.x;position.y=from.y;position.z=from.z;
            bool inRange=towers.count(sender)?horizontalSeparation(from,to)<=range:distance(to,position)<range;
            if(inRange&&added.insert(pathKey(sender,receiver)).second)candidates.push_back({sender,receiver,from,to});
        };
        auto addRoute=[&](uint32_t sender,uint32_t receiver,const State& from,const State& to,float range){
            add(sender,receiver,from,to,range);
            if(towersEnabled)for(auto& [tid,t]:towers)if(t.active&&time-t.updated<5000){add(sender,tid,from,t,range);add(tid,receiver,t,to,towerRange+500.f);}
        };
        if(towersEnabled)for(auto& [a,ta]:towers)if(ta.active&&time-ta.updated<5000)for(auto& [b,tb]:towers)if(a!=b&&tb.active&&time-tb.updated<5000)add(a,b,ta,tb,towerRange);
        for(auto& [id,p]:peers){
            if(!p.state.active||time-p.state.updated>1500)continue;
            if(p.lastRadio&&time-p.lastRadio<1000&&p.state.radioTransmit){
                for(auto& [targetId,target]:peers){
                    if(id!=targetId&&target.state.active&&target.state.hearing&&time-target.state.updated<1500&&(radioMatch(p.at(p.lastRadioIndex),target.radio,p.lastRadioSlot)||radioMatch(p.at(p.lastRadioIndex),target.longRadio,p.lastRadioSlot)||target.scanner.contains(p.lastRadioSlot==1?p.at(p.lastRadioIndex).primary:p.at(p.lastRadioIndex).additional,p.lastRadioSlot==1?p.at(p.lastRadioIndex).primaryCode:p.at(p.lastRadioIndex).additionalCode,target.radio,target.longRadio,time)))addRoute(id,targetId,p.state,target.state,effectiveRange(p.at(p.lastRadioIndex)));
                }
            }
            if(p.debug&&p.debug->radioSlot&&p.state.hearing&&time-p.debug->start>=debugCaptureMs&&(radioMatch(p.debug->radio,p.radio,p.debug->radioSlot)||radioMatch(p.debug->radio,p.longRadio,p.debug->radioSlot)))addRoute(id|0x80000000u,id,p.debug->source,p.state,effectiveRange(p.debug->radio));
        }
        std::ostringstream out;out<<'[';
        auto count=std::min(size_t(16),candidates.size());
        for(size_t i=0;i<count;i++){
            auto& r=candidates[(pathCursor+i)%candidates.size()];if(i)out<<',';
            out<<"[\""<<r.sender<<"\",\""<<r.receiver<<"\",["<<r.from.x<<','<<r.from.y<<','<<r.from.z<<"],["<<r.to.x<<','<<r.to.y<<','<<r.to.z<<"]]";
        }
        if(!candidates.empty())pathCursor=(pathCursor+count)%candidates.size();
        out<<']';return out.str();
    }
    std::string grant(uint32_t id) {
        std::array<unsigned char,32> raw{}; random(raw.data(),raw.size());
        auto k=std::make_shared<Key>(raw); std::lock_guard lock(mutex);
        if(!running) throw std::runtime_error("Voice server is not running");
        if(!peers.count(id) && std::count_if(peers.begin(),peers.end(),[](const auto& entry){return !entry.second.vehicleReceiver;})>=maxPeers) throw std::runtime_error("Voice server prototype is full");
        for(auto it=paths.begin();it!=paths.end();){if((uint32_t(it->first>>32)&0x7fffffffu)==id||uint32_t(it->first)==id)it=paths.erase(it);else ++it;}
        Peer p; p.key=k; peers[id]=p; return hex(raw);
    }
    void update(uint32_t id,const State& state) {std::lock_guard lock(mutex); auto p=peers.find(id); if(p!=peers.end())p->second.state=state;}
    void scan(uint32_t id,const std::vector<ScanChannel>& channels){std::lock_guard lock(mutex);auto p=peers.find(id);if(p!=peers.end())p->second.scanner.configure(channels,now());}
    void updateRadio(uint32_t id,const RadioState& radio,int index=0) {std::lock_guard lock(mutex);auto p=peers.find(id);if(p!=peers.end())p->second.at(index)=radio;}
    void mounted(uint32_t id,bool enabled,uint32_t station=0){std::lock_guard lock(mutex);auto p=peers.find(id);if(p!=peers.end()){p->second.mountedSpeaker=enabled;p->second.mountedStation=station;}}
    void vehicleRadio(uint32_t id,const State& state,const RadioState& radio){
        if(id<1000000||id>=10000000)throw std::runtime_error("Invalid vehicle receiver");
        std::lock_guard lock(mutex);
        if(!radio.active){peers.erase(id);return;}
        auto& p=peers[id];p.vehicleReceiver=true;p.state=state;p.last=now();p.longRadio=radio;p.longRadio.speaker=true;
    }
    void fieldRadio(uint32_t id,const State& state,RadioState radio,bool speaker){
        if(id<6000000||id>=9000000)throw std::runtime_error("Invalid field radio receiver");
        std::lock_guard lock(mutex);auto& p=peers[id];p.vehicleReceiver=true;p.fieldReceiver=true;p.fieldSpeaker=speaker;
        p.state=state;p.state.active=true;p.state.hearing=true;p.state.updated=now();p.last=now();radio.active=true;radio.speaker=true;p.radio.active=false;p.longRadio.active=false;p.at(radio.primary<1000?1:0)=radio;
    }
    void fieldBind(uint32_t id,uint32_t sr,uint32_t lr,uint32_t handset){
        std::lock_guard lock(mutex);auto p=peers.find(id);if(p==peers.end()||p->second.vehicleReceiver)return;
        p->second.fieldRadios={sr,lr};p->second.handset=handset;p->second.fieldBindingUpdated=now();
    }
    std::string speakerActivity(){
        std::lock_guard lock(mutex);std::ostringstream out;out<<'[';bool comma=false;
        for(auto& [id,p]:peers)if(p.speakerHeard&&now()-p.speakerHeard<500){if(comma)out<<',';comma=true;out<<'['<<id<<','<<p.speakerVolume<<']';}
        out<<']';return out.str();
    }
    std::string musicActivity(){std::lock_guard lock(mutex);std::string out="[";bool comma=false;for(const auto& [id,g]:music)if(g.heard&&now()-g.heard<500){if(comma)out+=",";comma=true;out+=std::to_string(id);}return out+"]";}
    void musicGrant(uint32_t speaker,uint32_t owner,const State& position,float volume,int eq,bool builtIn=false,bool outside=false,float opening=0){
        if(!std::isfinite(opening)||opening<0||opening>1||!speaker||speaker>4096||!std::isfinite(position.x)||!std::isfinite(position.y)||!std::isfinite(position.z)||!std::isfinite(volume)||volume<0||volume>1||eq<0||eq>4)throw std::runtime_error("Invalid music grant");
        std::lock_guard lock(mutex);for(auto it=music.begin();it!=music.end();)if(now()-it->second.updated>2000)it=music.erase(it);else ++it;if(!owner){music.erase(speaker);return;}
        if((owner!=UINT32_MAX&&!peers.count(owner))||(!music.count(speaker)&&music.size()>=8))return;
        auto& grant=music[speaker];grant.opening=opening;grant.builtIn=builtIn;grant.outside=outside||(builtIn&&(position.cabin==0||position.cabin==4));grant.owner=owner;grant.position=position;grant.volume=volume;grant.eq=eq;grant.updated=now();
    }
    void stationTune(uint32_t emitter,uint32_t station,float quality){
        if(!emitter||emitter>4096||station>8||!std::isfinite(quality)||quality<0||quality>1)throw std::runtime_error("Invalid station receiver");
        std::lock_guard lock(mutex);if(!station){stationTunes.erase(emitter);return;}stationTunes[emitter]={station,quality,now()};
    }
    void stationMic(uint32_t peer,uint32_t station){
        if(!peer||station>8)throw std::runtime_error("Invalid station microphone");
        std::lock_guard lock(mutex);if(!station){stationMics.erase(peer);return;}stationMics[peer]={station,now()};
    }
    std::deque<std::pair<uint32_t,Frame>> takeStationSpeech(){std::lock_guard lock(mutex);auto result=std::move(stationSpeech);stationSpeech.clear();return result;}
    void stationFrame(uint32_t station,const Frame& frame){
        std::lock_guard lock(mutex);auto time=now();
        for(auto it=stationTunes.begin();it!=stationTunes.end();){
            if(time-it->second.updated>1500){it=stationTunes.erase(it);continue;}
            auto& tune=it->second;auto g=music.find(it->first);
            if(tune.station==station&&tune.quality>0&&g!=music.end()&&g->second.owner==UINT32_MAX&&time-g->second.updated<1000){
                Frame f=frame;f.emitter=it->first;if(tune.quality<1){auto pcm=musicDecode(f);for(auto& sample:pcm)sample=int16_t(sample*tune.quality);musicEncode(pcm,f);}deliverMusic(f,g->second,time);
            }++it;
        }
    }
    void zeus(uint32_t id,const ZeusListening& value){std::lock_guard lock(mutex);auto p=peers.find(id);if(p!=peers.end()){if(p->second.listening.mode!=value.mode||p->second.listening.monitorPeer!=value.monitorPeer||p->second.listening.monitorVehicle!=value.monitorVehicle)p->second.heardRadio.clear();if(p->second.listening.mode!=value.mode||monitorToken(p->second.listening)!=monitorToken(value))p->second.routeHints.clear();p->second.listening=value;}}
    void phone(uint32_t id,uint32_t partner){std::lock_guard lock(mutex);auto p=peers.find(id);if(p!=peers.end()){p->second.phonePartner=partner;p->second.phoneUpdated=now();}}
    void revoke(uint32_t id) {std::lock_guard lock(mutex); peers.erase(id);for(auto it=music.begin();it!=music.end();)if(it->second.owner==id)it=music.erase(it);else ++it;for(auto it=paths.begin();it!=paths.end();){if((uint32_t(it->first>>32)&0x7fffffffu)==id||uint32_t(it->first)==id)it=paths.erase(it);else ++it;}}
    void debug(uint32_t id,bool enabled,const State& source) {
        std::lock_guard lock(mutex);auto p=peers.find(id);
        if(p==peers.end())throw std::runtime_error("Debug speaker requires a voice session");
        p->second.debug.reset();
        paths.erase(pathKey(id|0x80000000u,id));
        if(enabled){auto clip=std::make_shared<DebugClip>();clip->source=source;clip->start=now();p->second.debug=clip;}
    }
    bool active()const{return running;}
    void debugRadio(uint32_t id,int slot,int index=0){
        std::lock_guard lock(mutex);auto p=peers.find(id);
        if(p==peers.end()||!p->second.at(index).active||now()-p->second.at(index).updated>1500||slot<1||slot>2)throw std::runtime_error("Radio diagnostic requires an active handheld");
        paths.erase(pathKey(id|0x80000000u,id));
        auto clip=std::make_shared<DebugClip>();clip->source=p->second.state;clip->radio=p->second.at(index);clip->radioIndex=index;clip->radioSlot=slot;clip->start=now();p->second.debug=clip;
    }
private:
    void deliverMusic(Frame f,MusicGrant& grant,uint64_t time){
                        auto decoded=musicDecode(f);double energy=0;for(auto value:decoded)energy+=double(value)*value;if(energy/musicSamples>10000)grant.heard=time;
                        f.x=grant.position.x;f.y=grant.position.y;f.z=grant.position.z;f.range=(grant.builtIn?(grant.outside?200.f:50.f):100.f)*grant.volume;
                        f.channel=int(grant.volume*100);f.code=grant.eq;
                        for(auto& [targetId,target]:peers){
                            if(target.vehicleReceiver||time-target.last>2000||(!target.listening.active(time)&&(!target.state.active||!target.state.hearing||time-target.state.updated>1500)))continue;
                            State exterior=grant.position;if(grant.builtIn){exterior.vehicle="-";exterior.cabin=0;exterior.exposed=true;}
                            auto route=chooseListening(exterior,grant.builtIn&&!grant.outside?f.range:musicDeliveryRange(f.range),target.state,target.listening,time,target.routeHints.count(f.emitter)?&target.routeHints.at(f.emitter):nullptr);
                            // Interior vehicle listeners remain audible regardless of exterior range.
                            for(int index=0;index<3;index++){
                                if(target.listening.active(time)?(index==0||(index==2&&!target.listening.hasSecondary)):(index!=0))continue;
                                auto seat=target.listening.at(index,target.state,time);
                                if(grant.builtIn&&grant.position.vehicle!="-"&&seat.vehicle==grant.position.vehicle){route={true,index,seat,{false,false,true,0}};break;}
                            }
                            if(grant.volume<=0||!route.audible)continue;
                            bool inside=grant.builtIn&&grant.position.vehicle!="-"&&route.state.vehicle==grant.position.vehicle;
                            f.x=inside?route.state.x:grant.position.x;f.y=inside?route.state.y:grant.position.y;f.z=inside?route.state.z:grant.position.z;
                            auto cabin=route.cabin;if(grant.builtIn&&!inside&&!grant.outside)cabin.loss+=float(std::clamp(grant.position.cabin,0,3))*(1-grant.opening);
                            f.slot=route.index;f.cabinLoss=cabin.loss;f.clearCabin=inside||cabin.shared;f.vehicle=0;
                            Header out;out.id=f.emitter|0x01000000u;out.type=11;out.sequence=++outgoing;
                            send(sock,target.endpoint,target.key->seal(out,f));
                        }
    }
    bool duplicateRadio(Peer& p,uint32_t sender,const Frame& f,uint64_t time){
        if(!p.listening.active(time)||!f.audioSequence)return false;
        uint64_t key=(uint64_t(sender&0x00ffffffu)<<32)|uint32_t(f.channel);
        auto& last=p.heardRadio[key];if(last>=f.audioSequence)return true;last=f.audioSequence;
        if(p.heardRadio.size()>256)p.heardRadio.clear();return false;
    }
    void monitorRadio(uint32_t sender,uint32_t receiver,Peer& original,const RadioState& rx,int slot,Frame frame,uint64_t time){
        if(rx.volume<=0)return;
        for(auto& [id,p]:peers){
            if(id==receiver||id==sender||!p.listening.active(time)||p.listening.mode!=3||time-p.last>2000)continue;
            bool matches=p.listening.monitorPeer==receiver;
            auto watched=peers.find(p.listening.monitorPeer);
            if(watched!=peers.end()&&(watched->second.mountedStation==receiver||watched->second.handset==receiver))matches=true;
            if(p.listening.monitorVehicle!="-"&&original.vehicleReceiver&&original.state.vehicle==p.listening.monitorVehicle)matches=true;
            if(!matches||duplicateRadio(p,sender,frame,time))continue;
            frame.emitter=monitorToken(p.listening);frame.cabinLoss=rx.volume;frame.clearCabin=rx.voiceEffects;frame.vehicle=slot==1?rx.primaryEar:rx.additionalEar;
            Header out;out.id=sender|0x41000000u;out.type=12;out.sequence=++outgoing;
            send(sock,p.endpoint,p.key->seal(out,frame));
        }
    }
    void deliverRadio(uint32_t sender,uint32_t receiver,Peer& target,const RadioState& tx,int txSlot,Frame frame,uint64_t time,bool diagnostic=false){
        if(!target.state.active||!target.state.hearing||time-target.state.updated>1500||time-target.last>2000)return;
        if(target.handset&&!target.fieldReceiver)return;
        frame.range=effectiveRange(tx);
        float quality=signal(sender,receiver,distance(target.state,frame),time,frame.range,txSlot==1?tx.primary:tx.additional);
        if(quality<=.01f)return;
        Frame delivered=frame;float speechGain=degradeRadio(delivered,quality,sender^receiver);
        bool activeMatch=false;
        for(int index=0;index<2;index++){const auto& rx=target.at(index);if(time-rx.updated<=1500&&radioMatch(tx,rx,txSlot))activeMatch=true;}
        if(activeMatch)target.scanner.active(time);
        const int scanChannel=txSlot==1?tx.primary:tx.additional,scanCode=txSlot==1?tx.primaryCode:tx.additionalCode;
        if(!activeMatch&&!diagnostic&&!target.vehicleReceiver&&target.scanner.receive(scanChannel,scanCode,target.radio,target.longRadio,time)){
            delivered.channel=scanChannel;delivered.code=scanCode;delivered.radioIndex=2;delivered.slot=1;
            Header out;out.id=sender|0x44000000u;out.type=4;out.sequence=++outgoing;
            send(sock,target.endpoint,target.key->seal(out,delivered));
        }
        bool fieldScan=!activeMatch&&target.fieldReceiver&&target.scanner.receive(scanChannel,scanCode,target.radio,target.longRadio,time);
        for(int index=0;index<2;index++){
            auto rx=target.at(index);
            if(target.fieldReceiver&&rx.active&&fieldScan){rx.primary=scanChannel;rx.primaryCode=scanCode;}
            if(!target.fieldReceiver&&rx.speaker&&target.fieldRadios[index]&&time-target.fieldBindingUpdated<1500)continue;
            if(index==1&&target.mountedSpeaker&&!diagnostic)continue;
            if(time-rx.updated>1500||!radioMatch(tx,rx,txSlot))continue;
            int channel=txSlot==1?tx.primary:tx.additional,code=txSlot==1?tx.primaryCode:tx.additionalCode;
            // Identical PRI/ADD tuning is rendered once, using primary's ear setting.
            int slot=channel==rx.primary&&code==rx.primaryCode?1:2;
            delivered.channel=channel;delivered.code=code;delivered.radioIndex=index;delivered.slot=slot;
            if(!diagnostic&&(!rx.speaker||target.vehicleReceiver))monitorRadio(sender,receiver,target,rx,slot,delivered,time);
            if(target.fieldReceiver){
                // Authenticated server bindings only. Both default nets and monitored traffic are heard at the handset.
                for(auto& [listenerId,listener]:peers){
                    if(listenerId==sender||listener.handset!=receiver||time-listener.fieldBindingUpdated>1500||time-listener.last>2000||!listener.state.active||!listener.state.hearing||time-listener.state.updated>1500||separation(listener.state,target.state)>5.5f)continue;
                    Frame handsetFrame=delivered;handsetFrame.radioIndex=fieldScan?2:index;
                    Header out;out.id=sender|0x40000000u|(fieldScan?0x04000000u:0u)|(slot==2?0x08000000u:0u);out.type=4;out.sequence=++outgoing;
                    send(sock,listener.endpoint,listener.key->seal(out,handsetFrame));
                }
                if(!target.fieldSpeaker)continue;
            }
            if(!rx.speaker){
                if(rx.volume>0&&duplicateRadio(target,sender,delivered,time))continue;
                Header out;out.id=sender|0x40000000u|(index?0x10000000u:0u)|(slot==2?0x08000000u:0u);out.type=4;out.sequence=++outgoing;
                send(sock,target.endpoint,target.key->seal(out,delivered));
            }else if(rx.volume>0){
                Frame audible=delivered;audible.x=target.state.x;audible.y=target.state.y;audible.z=target.state.z;audible.range=10;audible.emitter=receiver;
                for(auto& value:audible.pcm)value=int16_t(value*rx.volume);
                double energy=0;for(auto value:frame.pcm)energy+=double(value)*value;
                if(!diagnostic&&speechGain>0&&energy/samples>10000){target.speakerHeard=time;target.speakerVolume=rx.volume*speechGain;}
                auto key=std::array<uint32_t,4>{sender,receiver,uint32_t(index),uint32_t(slot)};
                auto& stream=speakerStreams[key];if(!stream)stream=nextSpeakerStream++;
                for(auto& [nearId,listener]:peers){
                    if(listener.vehicleReceiver||(listener.handset==receiver&&time-listener.fieldBindingUpdated<1500))continue;
                    if(diagnostic&&nearId!=receiver)continue;
                    if(time-listener.last>2000||(!listener.listening.active(time)&&(!listener.state.active||!listener.state.hearing||time-listener.state.updated>1500)))continue;
                    auto route=chooseListening(target.state,10,listener.state,listener.listening,time,listener.routeHints.count(receiver)?&listener.routeHints.at(receiver):nullptr);if(!route.audible)continue;
                    auto cabin=route.cabin;audible.slot=route.index;audible.cabinLoss=cabin.loss;audible.clearCabin=cabin.shared;
                    Header out;out.id=stream|0x04000000u|(diagnostic?0x80000000u:0u);out.type=9;out.sequence=++outgoing;
                    send(sock,listener.endpoint,listener.key->seal(out,audible));
                }
            }
        }
    }
    void loop() noexcept {
        try {
            while(running) {
                for(int n=0;n<128;n++) {
                    Bytes wire; sockaddr_in from{}; if(!receive(sock,wire,from))break;
                    if(wire.size()<sizeof(Header))continue;
                    Header h; memcpy(&h,wire.data(),sizeof(h));
                    std::lock_guard lock(mutex);
                    if(h.type!=0 && h.type!=13 && ((h.type==11)!=musicOnly))continue;
                    auto it=peers.find(h.id); if(it==peers.end())continue;
                    auto& p=it->second;if(p.vehicleReceiver)continue; auto time=now();
                    if(time-p.window>=1000){p.window=time;p.packets=0;}
                    if(++p.packets>220)continue;
                    Frame f;
                    if(!p.key->open(wire,h,f) || h.sequence<=p.sequence || h.type==2)continue;
                    p.sequence=h.sequence;p.endpoint=from;p.last=time;
                    if(h.type==0) {Header ack; ack.id=h.id;ack.type=2;ack.sequence=++outgoing;send(sock,from,p.key->seal(ack,Frame{}));continue;}
                    if(h.type==13){
                        if(!p.listening.active(time)||!p.listening.hasSecondary||!f.emitter||!std::isfinite(f.x)||!std::isfinite(f.y)||!std::isfinite(f.z)||!std::isfinite(f.range)||f.x<0||f.x>3||f.z<0||f.z>3||f.y<0||f.y>1||f.range<0||f.range>1||f.slot<1||f.slot>2)continue;
                        for(auto hint=p.routeHints.begin();hint!=p.routeHints.end();)if(time-hint->second.updated>2000)hint=p.routeHints.erase(hint);else ++hint;
                        if(p.routeHints.size()<64||p.routeHints.count(f.emitter))p.routeHints[f.emitter]={{f.x,f.z},{f.y,f.range},f.slot,time,0};
                        continue;
                    }
                    if(h.type==11){
                        auto g=music.find(f.emitter);
                        if(g==music.end()||g->second.owner!=h.id||time-g->second.updated>1000)continue;
                        auto& grant=g->second;
                        // WAN jitter may deliver several valid 20 ms frames together.
                        // Bound sustained throughput without rejecting closely spaced arrivals.
                        grant.credit=std::min(10.,grant.credit+double(time-grant.last)*.05);grant.last=time;
                        if(grant.credit<1.)continue;grant.credit-=1.;
                        deliverMusic(f,grant,time);
                        continue;
                    }
                    if(!p.state.active || time-p.state.updated>1500)continue;
                    if(h.type==14){
                        auto mic=stationMics.find(h.id);
                        if(mic!=stationMics.end()&&time-mic->second.updated<1000&&p.state.radioTransmit){
                            if(stationSpeech.size()<100)stationSpeech.emplace_back(mic->second.station,f);
                        }continue;
                    }
                    if(h.type==3){
                        if(p.debug&&!(p.debug->radioSlot?p.state.radioTransmit:p.state.proximityTransmit))continue;
                        if(p.debug && time-p.debug->start<debugCaptureMs){p.debug->recording.insert(f);}
                        continue; // Diagnostic capture is private and never relayed to other players.
                    }
                    f.cabinLoss=0;f.clearCabin=0;f.vehicle=0;
                    f.x=p.state.x;f.y=p.state.y;f.z=p.state.z;f.range=p.state.range;
                    if(h.type==6){
                        auto target=peers.find(p.phonePartner);
                        if(!p.state.radioTransmit||!p.phonePartner||time-p.phoneUpdated>2000||target==peers.end())continue;
                        auto& listener=target->second;
                        if(listener.phonePartner!=h.id||time-listener.phoneUpdated>2000||!listener.state.active||!listener.state.hearing||time-listener.state.updated>1500||time-listener.last>2000)continue;
                        f.range=1;
                        Header out;out.id=h.id|0x20000000u;out.type=6;out.sequence=++outgoing;
                        send(sock,listener.endpoint,listener.key->seal(out,f));
                        continue;
                    }
                    bool radio=h.type==4||h.type==5||h.type==7||h.type==8;
                    if(!radio&&h.type!=1)continue;
                    if(!(radio?p.state.radioTransmit:p.state.proximityTransmit))continue;
                    int txIndex=h.type>=7?1:0,txSlot=int(h.type)-(txIndex?6:3);
                    if(radio){
                        if(p.handset&&time-p.fieldBindingUpdated>=1500)continue;
                        auto tx=p.at(txIndex);uint32_t source=h.id;
                        uint32_t physical=time-p.fieldBindingUpdated<1500?(p.handset?p.handset:p.fieldRadios[txIndex]):0;
                        if(physical){
                            auto station=peers.find(physical);
                            if(station==peers.end()||!station->second.fieldReceiver||time-station->second.state.updated>1500)continue;
                            auto& physicalRadio=station->second;
                            int physicalIndex=physicalRadio.longRadio.active?1:0;
                            if(p.handset&&(txIndex!=physicalIndex||separation(p.state,physicalRadio.state)>5.5f))continue;
                            // One transmitter per physical set, shared by its carrier and handset user.
                            if(physicalRadio.transmitter!=h.id&&time<physicalRadio.transmitterUntil)continue;
                            physicalRadio.transmitter=h.id;physicalRadio.transmitterUntil=time+250;
                            tx=physicalRadio.at(physicalIndex);source=physical;f.x=physicalRadio.state.x;f.y=physicalRadio.state.y;f.z=physicalRadio.state.z;
                            physicalRadio.lastRadio=time;physicalRadio.lastRadioSlot=txSlot;physicalRadio.lastRadioIndex=physicalIndex;
                        }
                        if(!tx.active||time-tx.updated>1500)continue;
                        p.lastRadio=time;p.lastRadioSlot=txSlot;p.lastRadioIndex=txIndex;
                        for(auto& [id,target]:peers)if(id!=h.id&&id!=source&&!(target.vehicleReceiver&&p.mountedSpeaker&&txIndex==1&&id==p.mountedStation))deliverRadio(source,id,target,tx,txSlot,f,time);
                    }else for(auto& [id,target]:peers){
                        if(target.vehicleReceiver||id==h.id||time-target.last>2000||(!target.listening.active(time)&&(time-target.state.updated>1500||!target.state.active||!target.state.hearing)))continue;
                        auto route=chooseListening(p.state,f.range,target.state,target.listening,time,target.routeHints.count(h.id)?&target.routeHints.at(h.id):nullptr);if(!route.audible)continue;
                        auto cabin=route.cabin;f.slot=route.index;f.cabinLoss=cabin.loss;f.clearCabin=cabin.shared;f.vehicle=vehicleToken(p.state);if(cabin.intercom)f.emitter=p.state.intercomAll?2:uint32_t(p.state.intercomGroup);
                        Header out;out.id=h.id|(cabin.intercom?0x02000000u:0u);out.type=cabin.intercom?10:1;out.sequence=++outgoing;
                        send(sock,target.endpoint,target.key->seal(out,f));
                    }
                }
                {
                    std::lock_guard lock(mutex);auto time=now();
                    for(auto& [id,p]:peers){
                        if(!p.debug)continue;
                        auto& clip=*p.debug;auto elapsed=time-clip.start;
                        if(elapsed>=debugTotalMs||!p.state.active||!p.state.hearing||time-p.state.updated>1500||time-p.last>2000){p.debug.reset();continue;}
                        if(elapsed<debugCaptureMs)continue;
                        for(auto tick:clip.playback.due(elapsed-debugCaptureMs)){
                            auto slot=tick%300;
                            if(slot>=debugFrames)continue; // One second gap between repeats.
                            Frame f=clip.recording.frames[slot];f.x=clip.source.x;f.y=clip.source.y;f.z=clip.source.z;f.range=p.state.range;
                            f.audioSequence=tick+1;
                            if(clip.radioSlot){
                                deliverRadio(id|0x80000000u,id,p,clip.radio,clip.radioSlot,f,time,true);
                                continue;
                            }
                            auto cabin=vehiclePath(clip.source,p.state);if(cabin.blocked||distance(p.state,f)>=f.range)continue;
                            f.cabinLoss=cabin.loss;f.clearCabin=cabin.shared;
                            Header out;out.id=id|0x80000000u|(clip.radioSlot?0x40000000u:0u);out.type=clip.radioSlot?4:1;out.sequence=++outgoing;
                            send(sock,p.endpoint,p.key->seal(out,f));
                        }
                    }
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
        } catch(...) {running=false;}
    }
};
struct Device {UINT index;std::string token,name;std::wstring endpoint;};
static std::string utf8(const wchar_t* value){
    int size=WideCharToMultiByte(CP_UTF8,0,value,-1,nullptr,0,nullptr,nullptr);
    if(size<=0)return "Audio device";
    std::string result(size,'\0');WideCharToMultiByte(CP_UTF8,0,value,-1,result.data(),size,nullptr,nullptr);result.pop_back();return result;
}
static std::vector<Device> devices(bool input){
    std::vector<Device> result;
    UINT count=input?waveInGetNumDevs():waveOutGetNumDevs();
    for(UINT i=0;i<count && result.size()<32;i++){
        DWORD bytes=0;
        auto message=[&](UINT msg,DWORD_PTR a,DWORD_PTR b){return input?waveInMessage(reinterpret_cast<HWAVEIN>(UINT_PTR(i)),msg,a,b):waveOutMessage(reinterpret_cast<HWAVEOUT>(UINT_PTR(i)),msg,a,b);};
        if(message(DRV_QUERYFUNCTIONINSTANCEIDSIZE,reinterpret_cast<DWORD_PTR>(&bytes),0)!=0||bytes==0||bytes>8192)continue;
        std::vector<wchar_t> endpoint(bytes/sizeof(wchar_t)+1,0);
        if(message(DRV_QUERYFUNCTIONINSTANCEID,reinterpret_cast<DWORD_PTR>(endpoint.data()),bytes)!=0)continue;
        BCRYPT_ALG_HANDLE alg=nullptr;check(BCryptOpenAlgorithmProvider(&alg,BCRYPT_SHA256_ALGORITHM,nullptr,0));
        std::array<unsigned char,32> digest{};
        auto status=BCryptHash(alg,nullptr,0,reinterpret_cast<PUCHAR>(endpoint.data()),ULONG(wcslen(endpoint.data())*sizeof(wchar_t)),digest.data(),ULONG(digest.size()));
        BCryptCloseAlgorithmProvider(alg,0);check(status);
        std::string name;
        if(input){WAVEINCAPSW caps{};if(waveInGetDevCapsW(i,&caps,sizeof(caps))!=0)continue;name=utf8(caps.szPname);}
        else{WAVEOUTCAPSW caps{};if(waveOutGetDevCapsW(i,&caps,sizeof(caps))!=0)continue;name=utf8(caps.szPname);}
        result.push_back({i,hex(digest),name,endpoint.data()});
    }
    return result;
}
static UINT resolveDevice(const std::string& token,bool input){
    if(token=="default")return WAVE_MAPPER;
    for(const auto& device:devices(input))if(device.token==token)return device.index;
    throw std::runtime_error(input?"Selected microphone is unavailable; select a connected device":"Selected playback device is unavailable; select a connected device");
}
static std::string quoteSqf(const std::string& value){std::string result="\"";for(char c:value){if(c=='\"')result+='\"';if(static_cast<unsigned char>(c)>=32)result+=c;}return result+'\"';}
static std::string deviceOptions(bool input){
    std::string values="[\"default\"",labels="[\"Windows default\"";
    for(const auto& device:devices(input)){values+=","+quoteSqf(device.token);labels+=","+quoteSqf(device.name+" ("+std::to_string(device.index+1)+")");}
    return "["+values+"],"+labels+"],0]";
}
static void audioCheck(HRESULT result,const char* message){if(FAILED(result))throw std::runtime_error(message);}
struct ComScope {
    HRESULT result=CoInitializeEx(nullptr,COINIT_MULTITHREADED);
    ComScope(){audioCheck(result,"Audio COM initialization failed");}
    ~ComScope(){if(SUCCEEDED(result))CoUninitialize();}
};
#include "../../speaker/native/music_source.hpp"
class LocalPlayback {
    Microsoft::WRL::ComPtr<IAudioClient> client;
    Microsoft::WRL::ComPtr<IAudioRenderClient> render;
    HANDLE event=nullptr;
    UINT32 capacity=0;int blockSamples=samples;
    std::deque<int16_t> pending;
    uint64_t underruns=0;
public:
    ~LocalPlayback(){close();}
    void open(const std::string& token,int rate=sampleRate){
        close();blockSamples=rate/50;
        Microsoft::WRL::ComPtr<IMMDeviceEnumerator> enumerator;
        audioCheck(CoCreateInstance(__uuidof(MMDeviceEnumerator),nullptr,CLSCTX_ALL,IID_PPV_ARGS(&enumerator)),"Playback enumeration failed");
        Microsoft::WRL::ComPtr<IMMDevice> device;
        if(token=="default")audioCheck(enumerator->GetDefaultAudioEndpoint(eRender,eConsole,&device),"Default playback device unavailable");
        else {
            std::wstring endpoint;
            for(const auto& entry:devices(false))if(entry.token==token){endpoint=entry.endpoint;break;}
            if(endpoint.empty())throw std::runtime_error("Selected playback device is unavailable; select a connected device");
            audioCheck(enumerator->GetDevice(endpoint.c_str(),&device),"Selected playback device unavailable");
        }
        audioCheck(device->Activate(__uuidof(IAudioClient),CLSCTX_ALL,nullptr,reinterpret_cast<void**>(client.GetAddressOf())),"Playback activation failed");
        WAVEFORMATEX format{};format.wFormatTag=WAVE_FORMAT_PCM;format.nChannels=2;format.nSamplesPerSec=rate;format.wBitsPerSample=16;format.nBlockAlign=4;format.nAvgBytesPerSec=rate*4;
        const DWORD flags=AUDCLNT_STREAMFLAGS_EVENTCALLBACK|AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM|AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY;
        audioCheck(client->Initialize(AUDCLNT_SHAREMODE_SHARED,flags,1000000,0,&format,nullptr),"Shared playback format initialization failed");
        event=CreateEventW(nullptr,FALSE,FALSE,nullptr);if(!event)throw std::runtime_error("Playback event failed");
        audioCheck(client->SetEventHandle(event),"Playback event setup failed");
        audioCheck(client->GetBufferSize(&capacity),"Playback buffer size failed");
        audioCheck(client->GetService(IID_PPV_ARGS(&render)),"Playback renderer unavailable");
        BYTE* initial=nullptr;audioCheck(render->GetBuffer(capacity,&initial),"Playback initial buffer failed");
        audioCheck(render->ReleaseBuffer(capacity,AUDCLNT_BUFFERFLAGS_SILENT),"Playback initial fill failed");
        underruns=0;audioCheck(client->Start(),"Playback start failed");
    }
    void close(){if(client)client->Stop();render.Reset();client.Reset();if(event)CloseHandle(event);event=nullptr;capacity=0;pending.clear();}
    size_t targetBlocks()const{return capacity/UINT32(blockSamples)+2;}
    size_t queued()const{
        UINT32 padding=0;audioCheck(client->GetCurrentPadding(&padding),"Playback device stopped responding");
        return (padding+pending.size()/2)/blockSamples;
    }
    template<size_t N> void append(const std::array<int16_t,N>& pcm){
        if(pending.size()+pcm.size()>size_t(blockSamples)*2*16)throw std::runtime_error("Playback queue overflow");
        pending.insert(pending.end(),pcm.begin(),pcm.end());
    }
    void pump(){
        UINT32 padding=0;audioCheck(client->GetCurrentPadding(&padding),"Playback device stopped responding");
        if(padding==0)++underruns;
        UINT32 available=capacity-padding;if(!available)return;
        BYTE* destination=nullptr;audioCheck(render->GetBuffer(available,&destination),"Playback buffer request failed");
        auto pcm=reinterpret_cast<int16_t*>(destination);
        for(size_t i=0;i<size_t(available)*2;i++){pcm[i]=pending.empty()?0:pending.front();if(!pending.empty())pending.pop_front();}
        audioCheck(render->ReleaseBuffer(available,0),"Playback buffer submission failed");
    }
    void wait(){if(event)WaitForSingleObject(event,2);else std::this_thread::sleep_for(std::chrono::milliseconds(2));}
    uint64_t underrunCount()const{return underruns;}
};
#include "audio_host_transport.hpp"
class Playback {
    LocalPlayback local;audio_host::Bridge remote;bool localOpen=false;
public:
    ~Playback(){close();}
    void open(const std::string& token,int rate=sampleRate){
        close();if(remote.open(token,rate))return;
        local.open(token,rate);localOpen=true;++audio_host::localStreams;
    }
    void close(){remote.close();local.close();if(localOpen){--audio_host::localStreams;localOpen=false;}}
    size_t queued()const{return remote.active()?remote.queued():local.queued();}
    size_t targetBlocks()const{return remote.active()?6:local.targetBlocks();}
    template<size_t N> void append(const std::array<int16_t,N>& pcm){if(remote.active())remote.append(pcm);else local.append(pcm);}
    void pump(){if(remote.active())remote.check();else local.pump();}
    void wait(){if(remote.active())Sleep(2);else local.wait();}
    uint64_t underrunCount()const{return remote.active()?0:local.underrunCount();}
};
#include "game_audio_capture.hpp"
class Audio {
    HWAVEIN input=nullptr;
    Playback output;
    struct InBuffer { WAVEHDR header{}; std::array<int16_t,samples> data{}; };
    std::array<InBuffer,6> inputs{};
    size_t captureIndex=0;
public:
    ~Audio(){close();}
    void open(const std::string& inputToken,const std::string& outputToken) {
        captureIndex=0;
        UINT inputDevice=resolveDevice(inputToken,true);
        WAVEFORMATEX fmt{};fmt.wFormatTag=WAVE_FORMAT_PCM;fmt.nChannels=1;fmt.nSamplesPerSec=sampleRate;fmt.wBitsPerSample=16;fmt.nBlockAlign=2;fmt.nAvgBytesPerSec=sampleRate*2;
        if(waveInOpen(&input,inputDevice,&fmt,0,0,CALLBACK_NULL)!=MMSYSERR_NOERROR)throw std::runtime_error("Microphone unavailable or unsupported");
        output.open(outputToken);
        for(auto& b:inputs) {
            b.header={};
            b.header.lpData=reinterpret_cast<LPSTR>(b.data.data());b.header.dwBufferLength=sizeof(b.data);
            if(waveInPrepareHeader(input,&b.header,sizeof(b.header))!=0 || waveInAddBuffer(input,&b.header,sizeof(b.header))!=0)throw std::runtime_error("Microphone buffer failed");
        }
        if(waveInStart(input)!=0)throw std::runtime_error("Microphone start failed");
    }
    void close() {
        if(input){waveInReset(input);for(auto& b:inputs)if(b.header.dwFlags&WHDR_PREPARED)waveInUnprepareHeader(input,&b.header,sizeof(b.header));waveInClose(input);input=nullptr;}
        output.close();
    }
    template<class F> void capture(F&& fn) {
        // Driver completes buffers in submission order. Requeue only after consumption.
        for(size_t i=0;i<inputs.size();i++) {
            auto& b=inputs[captureIndex];if(!(b.header.dwFlags&WHDR_DONE))break;
            if(b.header.dwBytesRecorded==sizeof(b.data)) fn(b.data);
            b.header.dwBytesRecorded=0;waveInAddBuffer(input,&b.header,sizeof(b.header));
            captureIndex=(captureIndex+1)%inputs.size();
        }
    }
    void play(const std::array<int16_t,samples*2>& pcm){output.append(pcm);}
    size_t queued()const{return output.queued();}
    void pump(){output.pump();}
    void wait(){output.wait();}
    uint64_t underruns()const{return output.underrunCount();}
};
struct AudioSequences {uint64_t voice=0;uint64_t nextVoice(){return ++voice;}};
class Client {
    IntelAudio intelAudio;
    std::atomic<uint32_t> phonePeer{0};
    std::atomic<uint64_t> stationMicUntil{0};
    struct AudioChoice {std::string input="default",output="default";uint64_t revision=0;};
    struct Pending {Frame frame;uint64_t time;};
    SOCKET sock=INVALID_SOCKET; sockaddr_in server{};
    std::shared_ptr<Key> key;
    uint32_t id=0; uint64_t outgoing=0;AudioSequences audioSequences;
    std::atomic<bool> running{false};std::thread worker;
    std::mutex mutex; State state; ZeusListening listening;std::map<uint32_t,RouteHint> routeHints; RadioState radio,longRadio; RadioScanner scanner; std::string error;
    std::atomic<uint64_t> activeReceiveUntil{0},scanReceiveUntil{0};
    std::atomic<int> scanFrequency{0};
    std::array<std::atomic<float>,4> slotGains{1.f,1.f,1.f,1.f};
    std::atomic<int> prioritySlot{-1};
    std::atomic<uint64_t> priorityUntil{0};
    AudioChoice audioChoice;
    std::map<uint32_t,uint64_t> lastSequence;
    std::map<uint32_t,std::deque<Pending>> queues;
    std::map<uint32_t,bool> primed;
    struct SourceInfo {Frame frame;uint64_t updated=0;float obstruction=0,muffling=0,volume=1;uint64_t checked=0;};
    std::map<uint32_t,SourceInfo> sources;
    std::map<uint32_t,AcousticFilter> filters;
    std::atomic<uint64_t> lastAck{0},lastSpeech{0},lastMouth{0},received{0},sent{0};
    std::atomic<bool> capturing{false};
    std::atomic<uint64_t> debugStarted{0};
    std::atomic<int> debugRadioSlot{0};
    std::atomic<int> debugRadioIndex{0};
    std::atomic<uint64_t> renderUnderruns{0};
    std::atomic<float> radioHiss{.2f};
    std::atomic<int> radioTx{0};
    std::atomic<float> backgroundGain{0};
    std::atomic<uint64_t> backgroundUntil{0};
    std::atomic<int> backgroundStatus{0};
public:
    void gameBackground(bool open,float gain){if(!std::isfinite(gain)||gain<0||gain>1)throw std::runtime_error("Invalid game background level");backgroundGain=gain;backgroundUntil=open?now()+1000:0;}
    std::string gameBackgroundStatus()const{
        if(backgroundUntil<now())return "PAUSED";
        if(audio_host::localStreams>0||audio_host::remoteStreams==0)return "AUDIO HOST REQUIRED";
        if(backgroundStatus==2)return "CAPTURE UNAVAILABLE";
        return backgroundStatus==1?"READY":"STARTING";
    }
    void setRadioHiss(float value){if(!std::isfinite(value)||value<0||value>1)throw std::runtime_error("Radio hiss must be between zero and one");radioHiss=value;}
    std::string radioStatus(){
        auto s=snapshot();auto shortRadio=radioSnapshot();auto lr=radioSnapshot(1);auto time=now();
        if(!connected())return "DISCONNECTED";
        if(!capturing)return "AUDIO UNAVAILABLE";
        if(!s.active||time-s.updated>1000)return "INACTIVE";
        if(!s.radioTransmit)return "TRANSMIT UNAVAILABLE";
        if(!s.microphone)return "MICROPHONE MUTED";
        if(radioTx)return radioTx>2?"TRANSMITTING LR":"TRANSMITTING SR";
        if((shortRadio.active&&time-shortRadio.updated<=1000)||(lr.active&&time-lr.updated<=1000))return "READY";
        return "NO ACTIVE RADIO";
    }
    ~Client(){stop();}
    void start(const std::string& address,uint16_t port,uint32_t peer,const std::string& secret,bool audio=true,const std::string& inputDevice="default",const std::string& outputDevice="default") {
        stop();server={};server.sin_family=AF_INET;server.sin_port=htons(port);
        server.sin_addr=resolveServerAddress(address);
        key=std::make_shared<Key>(unhex(secret));id=peer;sock=socketAt(0);outgoing=0;audioSequences={};
        lastAck=0;lastSpeech=0;lastMouth=0;stationMicUntil=0;received=0;sent=0;phonePeer=0;lastSequence.clear();queues.clear();primed.clear();
        {std::lock_guard lock(mutex);error.clear();state=State{};radio=RadioState{};longRadio=RadioState{};sources.clear();filters.clear();audioChoice={inputDevice,outputDevice,audioChoice.revision+1};}
        running=true;worker=std::thread([this,audio]{loop(audio);});
    }
    void stop(){running=false;if(worker.joinable())worker.join();intelAudio.reset();if(sock!=INVALID_SOCKET)closesocket(sock);sock=INVALID_SOCKET;capturing=false;lastSpeech=0;lastMouth=0;lastAck=0;debugStarted=0;std::lock_guard lock(mutex);sources.clear();filters.clear();}
    std::string intel(const std::string& action,std::istringstream& in){
        if(action=="begin"){if(!capturing)throw std::runtime_error("Voice microphone is not ready");intelAudio.begin();return "OK";}
        if(action=="finish")return std::to_string(intelAudio.finish());
        if(action=="read"){size_t index;if(!(in>>index))throw std::runtime_error("Missing chunk");return intelAudio.read(index);}
        if(action=="load"){size_t index;std::string data;if(!(in>>index>>data))throw std::runtime_error("Missing recording data");intelAudio.load(index,data);return "OK";}
        if(action=="play"){if(!capturing)throw std::runtime_error("Voice playback is not ready");intelAudio.play();return "OK";}
        if(action=="stop"){intelAudio.stop();return "OK";}
        if(action=="reset"){intelAudio.reset();return "OK";}
        throw std::runtime_error("Unknown intel audio command");
    }
    void debugCapture(bool enabled,int slot=0,int index=0){debugRadioIndex=index;debugRadioSlot=slot;debugStarted=enabled?now():0;}
    void selectDevices(const std::string& input,const std::string& output){
        std::lock_guard lock(mutex);audioChoice={input,output,audioChoice.revision+1};
    }
    void zeus(const ZeusListening& value){std::lock_guard lock(mutex);if(listening.mode!=value.mode||listening.secondary.vehicle!=value.secondary.vehicle||monitorToken(listening)!=monitorToken(value)){sources.clear();routeHints.clear();}listening=value;}
    void routeHint(uint32_t emitter,const RouteHint& hint){std::lock_guard lock(mutex);if(routeHints.size()<64||routeHints.count(emitter)){auto lastHintSent=routeHints[emitter].sent;routeHints[emitter]=hint;routeHints[emitter].sent=lastHintSent;}}
    ZeusListening zeusSnapshot(){std::lock_guard lock(mutex);return listening;}
    void update(const State& value){std::lock_guard lock(mutex);state=value;}
    State snapshot(){std::lock_guard lock(mutex);return state;}
    void scan(const std::vector<ScanChannel>& channels){std::lock_guard lock(mutex);scanner.configure(channels,now());}
    RadioScanner scanSnapshot(){std::lock_guard lock(mutex);return scanner;}
    std::string scanStatus(){return activeReceiveUntil>now()?"ACTIVE CHANNEL PRIORITY":(scanReceiveUntil>now()?std::to_string(scanFrequency.load()):"SCANNING");}
    void radioMix(int slot,float gain,int priority){if(slot<0||slot>3||!std::isfinite(gain)||gain<0||gain>1||priority< -1||priority>3)throw std::runtime_error("Invalid radio mix");slotGains[slot]=gain;prioritySlot=priority;}
    void updateRadio(const RadioState& value,int index=0){std::lock_guard lock(mutex);(index?longRadio:radio)=value;}
    void phone(uint32_t partner){phonePeer=partner;}
    void stationMicrophone(bool held){stationMicUntil=held?now()+750:0;}
    RadioState radioSnapshot(int index=0){std::lock_guard lock(mutex);return index?longRadio:radio;}
    std::string sourceList(){
        std::lock_guard lock(mutex);std::ostringstream out;out<<'[';bool comma=false;auto time=now();
        for(auto it=sources.begin();it!=sources.end();){
            if(time-it->second.updated>1500){it=sources.erase(it);continue;}
            auto& f=it->second.frame;if(comma)out<<',';comma=true;
            out<<"[\""<<it->first<<"\","<<f.x<<','<<f.y<<','<<f.z<<','<<((it->first&0x80000000u)?"true":"false")<<",\""<<(f.emitter?f.emitter:it->first)<<"\","<<f.slot<<"]";++it;
        }
        out<<']';return out.str();
    }
    void occlusion(uint32_t peer,float strength,float muffling=-1,float volume=-1){
        if(!std::isfinite(strength)||strength<0||strength>3)throw std::runtime_error("Invalid obstruction strength");
        if(muffling<0)muffling=strength;
        if(volume<0)volume=std::pow(.8f,strength);
        if(!std::isfinite(muffling)||muffling>3||!std::isfinite(volume)||volume>1)throw std::runtime_error("Invalid acoustic filter parameters");
        std::lock_guard lock(mutex);auto it=sources.find(peer);if(it==sources.end())return;
        it->second.obstruction=strength;it->second.muffling=muffling;it->second.volume=volume;it->second.checked=now();
    }
    std::array<float,3> acousticPath(uint32_t peer){
        std::lock_guard lock(mutex);auto it=sources.find(peer);
        if(it==sources.end()||!it->second.checked||now()-it->second.checked>=1000)return {-1,0,0};
        return {it->second.obstruction,it->second.muffling,it->second.volume};
    }
    float obstruction(uint32_t peer){return acousticPath(peer)[0];}
    bool connected()const{return running && lastAck && now()-lastAck<2000;}
    uint64_t rx()const{return received;}
    uint64_t underruns()const{return renderUnderruns;}
    void transmit(const std::array<int16_t,samples>& pcm,uint32_t type=1) {
        Frame frame;frame.pcm=pcm;frame.audioSequence=audioSequences.nextVoice();
        Header h;h.id=id;h.type=type;h.sequence=++outgoing;send(sock,server,key->seal(h,frame));++sent;
    }
    bool mouth(){std::lock_guard lock(mutex);return state.active&&state.microphone&&(state.proximityTransmit||state.radioTransmit)&&connected()&&lastMouth&&now()-lastMouth<120;}
    std::string status(){std::lock_guard lock(mutex);std::ostringstream out;
        out<<'['<<(connected()?"true":"false")<<','<<(capturing?"true":"false")<<','<<(lastSpeech && now()-lastSpeech<250?"true":"false")<<",\""<<error<<"\","<<received<<','<<sent<<']';return out.str();}
private:
    void loop(bool useAudio)noexcept {
        try {
            ComScope com;
            Audio audio;
            GameBackground gameBackground;
            uint64_t appliedAudio=UINT64_MAX;
            uint64_t heartbeat=0,hold=0,hintClock=0;
            RadioCues radioCues;
            ConnectionCue connectionCue;
            std::map<uint32_t,RadioFilter> radioFilters;
            std::map<uint32_t,IntercomFilter> intercomFilters;
            struct Reception {uint64_t time;int index,ear;float volume;};
            std::map<uint32_t,Reception> radioReception;
            int previousTransmit=0;float previousTransmitVolume=0;int previousListenMode=0;uint32_t previousMonitor=0;
            while(running){
                AudioChoice requested;
                {std::lock_guard lock(mutex);requested=audioChoice;}
                if(useAudio&&requested.revision!=appliedAudio){
                    capturing=false;audio.close();
                    try {
                        audio.open(requested.input,requested.output);capturing=true;
                        std::lock_guard lock(mutex);error.clear();
                    }catch(const std::exception& ex){
                        audio.close();std::lock_guard lock(mutex);error=ex.what();
                    }
                    appliedAudio=requested.revision;
                }
                auto time=now();auto current=snapshot();if(time-current.updated>1000)current.active=false;auto listeningNow=zeusSnapshot();bool observing=listeningNow.active(time);bool canHear=(current.active&&current.hearing)||observing;
                if(previousListenMode!=(observing?listeningNow.mode:0)||previousMonitor!=monitorToken(listeningNow)){
                    queues.clear();primed.clear();filters.clear();radioFilters.clear();intercomFilters.clear();radioReception.clear();previousListenMode=observing?listeningNow.mode:0;previousMonitor=monitorToken(listeningNow);
                }
                connectionCue.update(connected());
                auto currentRadio=radioSnapshot();auto currentLong=radioSnapshot(1);auto currentScan=scanSnapshot();
                if(time-currentLong.updated>1000)currentLong.active=false;
                if(time-currentRadio.updated>1000)currentRadio.active=false;
                auto txRadio=currentLong.active&&currentLong.transmit?currentLong:currentRadio;
                int txIndex=currentLong.active&&currentLong.transmit?1:0;
                if(time-currentRadio.updated>1000)currentRadio.active=false;
                if(time-current.updated>1000)current.active=false;
                auto diagnosticStart=debugStarted.load();
                bool diagnostic=diagnosticStart&&time-diagnosticStart<debugTotalMs;
                bool canTransmit=current.active&&current.radioTransmit&&current.microphone&&connected()&&txRadio.active;
                int transmitSlot=canTransmit?txRadio.transmit:0;
                if(diagnostic&&(time-diagnosticStart>=debugCaptureMs||transmitSlot!=debugRadioSlot.load()||txIndex!=debugRadioIndex.load()))transmitSlot=0;
                int transmitIdentity=transmitSlot?transmitSlot+txIndex*2:0;
                radioTx=transmitIdentity;
                bool captureGame=useAudio&&capturing&&current.active&&connected()&&backgroundUntil>time&&audio_host::localStreams==0&&audio_host::remoteStreams>0;
                gameBackground.request(captureGame&&transmitSlot>0);
                backgroundStatus=gameBackground.status.load();
                if(transmitIdentity!=previousTransmit){
                    if(previousTransmit)radioCues.push(false,false,0,previousTransmitVolume,previousTransmit>2);
                    if(transmitSlot)radioCues.push(true,false,0,txRadio.volume,txIndex==1);
                    previousTransmit=transmitIdentity;previousTransmitVolume=txRadio.volume;
                }
                for(auto it=radioReception.begin();it!=radioReception.end();){
                    auto& rx=it->second.index?currentLong:currentRadio;
                    if(!canHear||(!(it->first&0x01000000u)&&!rx.active)||((it->first&0x01000000u)&&(!observing||listeningNow.mode!=3))||time-it->second.time>300){
                        if(current.active&&rx.active)radioCues.push(false,true,it->second.ear,it->second.volume,it->second.index==1);
                        radioFilters.erase(it->first);it=radioReception.erase(it);
                    }else ++it;
                }
                if(time-heartbeat>=500){Header h;h.id=id;h.sequence=++outgoing;send(sock,server,key->seal(h,Frame{}));heartbeat=time;}
                if(observing&&listeningNow.hasSecondary&&time-hintClock>=250){
                    hintClock=time;std::lock_guard lock(mutex);int count=0;
                    for(auto it=routeHints.begin();it!=routeHints.end();){auto& hint=it->second;if(time-hint.updated>2000){it=routeHints.erase(it);continue;}
                        if(count<16&&time-hint.sent>=500){Frame data;data.emitter=it->first;data.x=hint.strength[0];data.y=hint.volume[0];data.z=hint.strength[1];data.range=hint.volume[1];data.slot=hint.preferred;Header h;h.id=id;h.type=13;h.sequence=++outgoing;send(sock,server,key->seal(h,data));hint.sent=time;++count;}++it;
                    }
                }
                for(int n=0;n<128;n++){
                    Bytes wire;sockaddr_in from{};if(!receive(sock,wire,from))break;
                    if(from.sin_addr.s_addr!=server.sin_addr.s_addr||from.sin_port!=server.sin_port)continue;
                    Header h;Frame f;if(!key->open(wire,h,f)||h.sequence<=lastSequence[h.id])continue;
                    lastSequence[h.id]=h.sequence;
                    if(h.type==2){lastAck=time;continue;}
                    if((h.id&0x80000000u) && (!debugStarted || time-debugStarted>=debugTotalMs))continue;
                    bool monitoredRadio=h.type==12&&(h.id&0x01000000u);
                    if(monitoredRadio&&(!observing||listeningNow.mode!=3||f.emitter!=monitorToken(listeningNow)||!std::isfinite(f.cabinLoss)||f.cabinLoss<0||f.cabinLoss>1||f.vehicle>2))continue;
                    bool radioPacket=(h.type==4||monitoredRadio)&&(h.id&0x40000000u);
                    bool speakerPacket=h.type==9&&(h.id&0x04000000u);
                    bool intercomPacket=h.type==10&&(h.id&0x02000000u);
                    auto receiveAt=listeningNow.at(f.slot,current,time);
                    if(intercomPacket&&!receiveIntercom(receiveAt,f))continue;
                    bool phonePacket=h.type==6&&(h.id&0x20000000u);
                    if(phonePacket&&(!phonePeer||(h.id&0x1fffffffu)!=phonePeer))continue;
                    if((h.type!=1&&!radioPacket&&!phonePacket&&!speakerPacket&&!intercomPacket)||!std::isfinite(f.x)||!std::isfinite(f.y)||!std::isfinite(f.z)||!std::isfinite(f.range)||f.range<=0||f.range>(radioPacket?400000:90))continue;
                    ++received;
                    if(radioPacket){
                        if(f.radioIndex==2&&!monitoredRadio){
                            if(time<activeReceiveUntil||!currentScan.contains(f.channel,f.code,currentRadio,currentLong,time))continue;
                            scanFrequency=f.channel;scanReceiveUntil=time+300;
                        }else {
                        if(f.radioIndex<0||f.radioIndex>1||f.slot<1||f.slot>2)continue;
                        auto& rx=f.radioIndex?currentLong:currentRadio;
                        if(!monitoredRadio&&(!rx.active||rx.speaker||(f.slot==1?rx.primary:rx.additional)!=f.channel||(f.slot==1?rx.primaryCode:rx.additionalCode)!=f.code))continue;
                        if(!monitoredRadio){activeReceiveUntil=time+700;scanReceiveUntil=0;if(prioritySlot==f.radioIndex*2+f.slot-1)priorityUntil=time+300;}
                        if(canHear){
                            int ear=monitoredRadio?int(f.vehicle):(f.slot==1?rx.primaryEar:rx.additionalEar);
                            float receiveVolume=monitoredRadio?std::clamp(f.cabinLoss,0.f,1.f):rx.volume*slotGains[f.radioIndex*2+f.slot-1];
                            if(!radioReception.count(h.id))radioCues.push(true,true,ear,receiveVolume,f.radioIndex==1);
                            radioReception[h.id]={time,f.radioIndex,ear,receiveVolume};
                        }
                        }
                    }
                    if(!radioPacket&&!phonePacket&&!intercomPacket){std::lock_guard lock(mutex);auto& source=sources[h.id];if(source.frame.slot!=f.slot)source.checked=0;source.frame=f;source.updated=time;}
                    if(canHear){auto& q=queues[h.id];if(q.size()>=8)q.pop_front();q.push_back({f,time});}
                }
                if(useAudio&&capturing)audio.capture([&](const auto& pcm){
                    if(intelAudio.capture(pcm)){lastSpeech=0;lastMouth=0;return;}
                    double energy=0;for(auto sample:pcm){double v=sample/32768.;energy+=v*v;}
                    bool above=std::sqrt(energy/samples)>=current.threshold;
                    if(above)hold=time+180;
                    auto debugStart=debugStarted.load();bool testing=debugStart&&time-debugStart<debugTotalMs;
                    lastMouth=mouthActivity(current,connected(),time<hold,txRadio.active&&txRadio.transmit>0,phonePeer!=0,testing)?time:0;
                    if(testing){
                        if(current.active&&current.microphone&&connected()&&time-debugStart<debugCaptureMs){
                            auto gated=pcm;int testSlot=debugRadioSlot.load();
                            if(testSlot?( !txRadio.active||txRadio.transmit!=testSlot||txIndex!=debugRadioIndex.load()):(time>=hold))gated.fill(0);
                            transmit(gated,3);
                        }
                        lastSpeech=0;lastMouth=0; // Private diagnostics do not trigger gameplay AI hearing.
                    }else if(current.active&&current.proximityTransmit&&current.microphone&&connected()&&(time<hold||current.intercomAll)){transmit(pcm);lastSpeech=time;}else lastSpeech=0;
                    if(!testing&&current.active&&current.radioTransmit&&current.microphone&&connected()&&txRadio.active&&txRadio.transmit>0){
                        auto radioPcm=pcm;if(captureGame)gameBackground.mix(radioPcm,backgroundGain.load());
                        transmit(radioPcm,uint32_t(txRadio.transmit+(txIndex?6:3)));
                    }
                    if(!testing&&time<stationMicUntil&&current.active&&current.radioTransmit&&current.microphone&&connected()){transmit(pcm,14);if(time<hold)lastMouth=time;}
                    if(!testing&&phonePeer&&current.active&&current.radioTransmit&&current.microphone&&connected()&&time<hold){transmit(pcm,6);}
                });
                // Refill from the audio engine's consumed frame count, not legacy header completion batches.
                for(int fill=0;useAudio&&capturing&&audio.queued()<6&&fill<8;fill++){
                    std::array<float,samples*2> sum{};
                    for(auto& [peer,q]:queues){
                        if((peer&0x80000000u) && (!debugStarted || time-debugStarted>=debugTotalMs)){q.clear();primed[peer]=false;continue;}
                        while(!q.empty()&&time-q.front().time>180)q.pop_front();
                        if(q.empty()||!canHear){q.clear();primed[peer]=false;continue;}
                        if(!primed[peer]){if(q.size()<3&&time-q.front().time<60)continue;primed[peer]=true;}
                        if(peer&0x02000000u){
                            auto f=q.front().frame;q.pop_front();
                            auto receiveAt=listeningNow.at(f.slot,current,time);
                            if(receiveIntercom(receiveAt,f))intercomFilters[peer].mix(f,sum,current.intercomGain);
                            else {q.clear();primed[peer]=false;intercomFilters.erase(peer);}
                            continue;
                        }
                        if(peer&0x20000000u){
                            if(!phonePeer||(peer&0x1fffffffu)!=phonePeer){q.clear();primed[peer]=false;continue;}
                            auto f=q.front().frame;q.pop_front();
                            for(int i=0;i<samples;i++){float value=f.pcm[i]*.7f*.70710678f;sum[i*2]+=value;sum[i*2+1]+=value;}
                            continue;
                        }
                        if(peer&0x40000000u){
                            auto f=q.front().frame;q.pop_front();
                            if(peer&0x01000000u){if(observing&&listeningNow.mode==3)radioFilters[peer].mix(f,std::clamp(f.cabinLoss,0.f,1.f),sum,f.clearCabin!=0,int(f.vehicle),radioHiss.load());continue;}
                            if(f.radioIndex==2){
                                if(time>=activeReceiveUntil&&currentScan.contains(f.channel,f.code,currentRadio,currentLong,time)){
                                    const auto& rx=f.channel<1000?currentLong:currentRadio;
                                    radioFilters[peer].mix(f,rx.volume*slotGains[f.channel<1000?2:0],sum,rx.voiceEffects,rx.primaryEar,radioHiss.load());
                                }else {q.clear();primed[peer]=false;radioFilters.erase(peer);}
                                continue;
                            }
                            auto& rx=f.radioIndex?currentLong:currentRadio;
                            int channel=f.slot==1?rx.primary:rx.additional,code=f.slot==1?rx.primaryCode:rx.additionalCode;
                            if(rx.active&&!rx.speaker&&channel==f.channel&&code==f.code){
                                radioFilters[peer].mix(f,rx.volume*slotGains[f.radioIndex*2+f.slot-1]*((time<priorityUntil&&prioritySlot!=f.radioIndex*2+f.slot-1)?.35f:1.f),sum,rx.voiceEffects,f.slot==1?rx.primaryEar:rx.additionalEar,radioHiss.load());
                            }
                            continue;
                        }
                        auto path=acousticPath(peer);if(q.front().frame.clearCabin)path={0,0,1};auto strength=path[0];
                        // Wait for a geometry result instead of playing an initially unfiltered burst.
                        if(strength<0){filters.erase(peer);continue;}
                        auto f=q.front().frame;q.pop_front();
                        if(peer&0x04000000u){
                            std::array<float,samples*2> filtered{};
                            radioFilters[peer].mix(f,1,filtered,currentRadio.voiceEffects,0,radioHiss.load());
                            for(int i=0;i<samples;i++)f.pcm[i]=int16_t(std::clamp(filtered[i*2]*1.41421356f,-32767.f,32767.f));
                        }
                        auto ear=listeningNow.at(f.slot,current,time);std::array<float,samples*2> world{};
                        filters[peer].mix(ear,f,std::max(strength,f.cabinLoss),world,std::max(path[1],f.cabinLoss),path[2]*std::pow(.65f,f.cabinLoss));
                        for(size_t n=0;n<world.size();n++)sum[n]+=world[n];
                    }
                    radioCues.mix(canHear?1.f:0.f,sum);
                    intelAudio.mix(sum);
                    connectionCue.mix(sum);
                    std::array<int16_t,samples*2> pcm;for(int i=0;i<samples*2;i++)pcm[i]=static_cast<int16_t>(std::clamp(sum[i],-32767.f,32767.f));audio.play(pcm);
                }
                if(useAudio&&capturing){audio.pump();renderUnderruns=audio.underruns();audio.wait();}
                else std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
            // Keep playback alive briefly during an orderly session shutdown.
            // No microphone capture or transmission occurs in this drain phase.
            if(useAudio&&capturing){
                connectionCue.update(false);
                auto drainUntil=now()+800;
                while(now()<drainUntil&&(connectionCue.pending()||audio.queued()>0)){
                    if(connectionCue.pending()&&audio.queued()<6){
                        std::array<float,samples*2> sum{};connectionCue.mix(sum);
                        std::array<int16_t,samples*2> pcm{};
                        for(int i=0;i<samples*2;i++)pcm[i]=static_cast<int16_t>(std::clamp(sum[i],-32767.f,32767.f));
                        audio.play(pcm);
                    }
                    audio.pump();audio.wait();
                }
            }
        }catch(const std::exception& ex){std::lock_guard lock(mutex);error=ex.what();running=false;}
        capturing=false;lastSpeech=0;lastMouth=0;
    }
};
#include "../../speaker/native/music_client.hpp"
#include "../../broadcast/native/station_service.hpp"
struct Runtime {Relay relay;Relay musicRelay{true};Client client;MusicClient musicClient;StationService stations{relay,musicRelay};Runtime(){WSADATA data;if(WSAStartup(MAKEWORD(2,2),&data)!=0)throw std::runtime_error("Winsock startup failed");}};
static Runtime& runtime(){static auto* instance=new Runtime;return *instance;}
static RadioState readRadio(std::istringstream& in,bool client){
    RadioState r;int enabled=0;
    in>>r.primary>>r.primaryCode>>r.additional>>r.additionalCode>>r.volume>>enabled;
    if(client){int effects=1;in>>r.transmit>>effects;if(effects!=0&&effects!=1)throw std::runtime_error("Invalid radio processing option");r.voiceEffects=effects!=0;}
    if(!in||r.primary<300||r.primary>5120||r.additional<300||r.additional>5120||r.primaryCode< -1||r.primaryCode>9999||r.additionalCode< -1||r.additionalCode>9999||!std::isfinite(r.volume)||r.volume<0||r.volume>1||r.transmit<0||r.transmit>2)throw std::runtime_error("Invalid radio state");
    // Range is accepted only on the trusted server game-state bridge, never from client audio.
    if(!client){
        in>>std::ws;
        if(!in.eof()){
            if(!(in>>r.nominalRange)||!std::isfinite(r.nominalRange)||r.nominalRange<50||r.nominalRange>400000)throw std::runtime_error("Invalid radio range profile");
            in>>std::ws;
            if(!in.eof()){
                int maximum=5120;
                if(!(in>>maximum)||(maximum!=999&&maximum!=5120)||r.primary>maximum||r.additional>maximum||r.primary<(maximum==999?300:1000)||r.additional<(maximum==999?300:1000))throw std::runtime_error("Radio tuning exceeds equipment band");
            }else in.clear();
        }else in.clear();
    }
    r.active=enabled!=0;r.updated=now();return r;
}
static void readIntercom(std::istringstream& in,State& s){
    in>>std::ws;
    if(in.eof()){in.clear();return;}
    int connected=1,all=0,phone=0;
    if(!(in>>s.intercomGroup>>connected>>all>>s.intercomGain>>phone)||s.intercomGroup<0||s.intercomGroup>2||
        connected<0||connected>1||all<0||all>1||phone<0||phone>1||!std::isfinite(s.intercomGain)||s.intercomGain<0||s.intercomGain>2)
        throw std::runtime_error("Invalid intercom policy");
    s.intercomConnected=connected!=0;s.intercomAll=all!=0;s.intercomPhone=phone!=0;
}
static State readState(std::istringstream& in,bool client){
    State s;int enabled=0;
    in>>s.x>>s.y>>s.z;
    if(client)in>>s.dx>>s.dy>>s.dz;
    in>>s.range>>enabled;
    int mic=1;
    if(client)in>>s.threshold>>s.gain>>mic;
    if(!in)throw std::runtime_error("Invalid voice state");
    in>>std::ws;
    if(!in.eof()){
        int hearing=1,proximity=1,radio=1;
        if(!(in>>hearing>>proximity>>radio)||hearing<0||hearing>1||proximity<0||proximity>1||radio<0||radio>1)throw std::runtime_error("Invalid communication policy");
        s.hearing=hearing!=0;s.proximityTransmit=proximity!=0;s.radioTransmit=radio!=0;
    }else in.clear();
    in>>std::ws;
    if(!in.eof()){
        int exposed=1;
        if(!(in>>s.vehicle>>s.cabin>>exposed)||s.cabin<0||s.cabin>4||exposed<0||exposed>1)throw std::runtime_error("Invalid vehicle policy");
        s.exposed=exposed!=0;
        if(s.vehicle=="-"){s.cabin=0;s.exposed=true;}
    }else in.clear();
    readIntercom(in,s);
    if(!in||!std::isfinite(s.x)||!std::isfinite(s.y)||!std::isfinite(s.z)||!std::isfinite(s.dx)||!std::isfinite(s.dy)||!std::isfinite(s.dz)||!std::isfinite(s.range)||!std::isfinite(s.threshold)||!std::isfinite(s.gain))throw std::runtime_error("Invalid voice state");
    s.range=std::clamp(s.range,0.f,90.f);s.threshold=std::clamp(s.threshold,.001f,.1f);s.gain=std::clamp(s.gain,0.f,2.f);s.active=enabled!=0;s.microphone=mic!=0;s.updated=now();return s;
}
static std::string command(const char* input){
    if (input && std::string(input).rfind("planfile_",0)==0) return fieldlink_plans::command(input);
    if (input && std::string(input).rfind("save_",0)==0) return fieldlink_save::command(input);
    auto& r=runtime();std::istringstream in(input?input:"");std::string op;in>>op;
    if(op=="broadcast_mic"){int held=0;if(!(in>>held)||held<0||held>1)throw std::runtime_error("Invalid microphone state");r.client.stationMicrophone(held!=0);return "OK";}
    if(op=="broadcast_mic_peer"){uint32_t peer,station;if(!(in>>peer>>station))throw std::runtime_error("Invalid broadcast authorization");r.relay.stationMic(peer,station);return "OK";}
    if(op=="broadcast_tune"){uint32_t emitter,station;float quality;if(!(in>>emitter>>station>>quality))throw std::runtime_error("Invalid station tuning");r.musicRelay.stationTune(emitter,station,quality);return "OK";}
    if(op=="broadcast"){std::string action;in>>action;return r.stations.command(action,in);}
    if(op=="music"){std::string action;in>>action;return r.musicClient.musicCommand(action,in);}
    if(op=="music_server"){int port;in>>port;if(!in||port<1024||port>65535)throw std::runtime_error("Invalid music UDP port");r.musicRelay.start(uint16_t(port));return "OK";}
    if(op=="music_grant_peer"){uint32_t id;in>>id;if(!in||!id)throw std::runtime_error("Invalid music peer");return r.musicRelay.grant(id);}
    if(op=="music_connect"){std::string host,secret,output="default";int port;uint32_t id;in>>host>>port>>id>>secret>>output;if(!in||!id||port<1024||port>65535)throw std::runtime_error("Invalid music session");r.musicClient.start(host,uint16_t(port),id,secret,true,"",output);return "OK";}
    if(op=="music_connection")return r.musicClient.status();
    if(op=="music_sources")return r.musicClient.sourceList();
    if(op=="music_device"){std::string output;in>>output;r.musicClient.selectDevices("",output);return "OK";}
    if(op=="music_occlusion"){uint32_t id;float strength,muffle,volume;if(!(in>>id>>strength>>muffle>>volume))throw std::runtime_error("Invalid music obstruction");int outdoor=0;if(in>>outdoor){if(outdoor<0||outdoor>1)throw std::runtime_error("Invalid outdoor path flag");}std::array<float,3> arrival{};bool routed=false;if(in>>arrival[0]){if(!(in>>arrival[1]>>arrival[2]))throw std::runtime_error("Invalid music arrival");routed=true;}r.musicClient.occlusion(id,strength,muffle,volume,outdoor!=0,routed?&arrival:nullptr);return "OK";}
    if(op=="music_activity")return r.musicRelay.musicActivity();
    if(op=="music_grant"){uint32_t id,owner;State state;float volume;int eq;if(!(in>>id>>owner>>state.x>>state.y>>state.z>>volume>>eq>>state.vehicle>>state.cabin))throw std::runtime_error("Invalid music grant");state.exposed=state.cabin==0;int builtIn=0,outside=0;in>>builtIn>>outside;float opening=0;in>>opening;r.musicRelay.musicGrant(id,owner,state,volume,eq,builtIn!=0,outside!=0,opening);return "OK";}
    if(op=="intel_audio"){std::string action;in>>action;return r.client.intel(action,in);}
    if(op=="version")return "Fieldlink voice and radio protocol 5";
    if(op=="radio_model"){int mode=0;float range=0;in>>mode>>range;std::string signature;std::getline(in,signature);if(!in)throw std::runtime_error("Invalid propagation policy");r.relay.model(mode,range,signature);return "OK";}
    if(op=="tower_policy"){int enabled=0,clean=0;float range=0;if(!(in>>enabled>>clean>>range)||(enabled!=0&&enabled!=1)||(clean!=0&&clean!=1))throw std::runtime_error("Invalid tower policy");std::string signature;std::getline(in,signature);r.relay.towerPolicy(enabled!=0,clean!=0,range,signature);return "OK";}
    if(op=="tower"){uint32_t id=0;int active=0;State s;if(!(in>>id>>s.x>>s.y>>s.z>>active)||(active!=0&&active!=1))throw std::runtime_error("Invalid tower state");s.active=active!=0;s.updated=now();r.relay.tower(id,s);return "OK";}
    if(op=="jamming_policy"){int mode;float strength;if(!(in>>mode>>strength))throw std::runtime_error("Invalid jamming policy");r.relay.jammingPolicy(mode,strength);return "OK";}
    if(op=="jamming_paths")return r.relay.requestedJammingPaths();
    if(op=="jamming_path"){
        uint32_t jammer,receiver;JammingPath path;
        if(!(in>>jammer>>receiver>>path.from[0]>>path.from[1]>>path.from[2]>>path.to[0]>>path.to[1]>>path.to[2]>>path.low>>path.high))throw std::runtime_error("Invalid jamming path");
        path.updated=now();r.relay.jammingPath(jammer,receiver,path);return "OK";
    }
    if(op=="jammer"){
        uint32_t id=0;int directional=0;Jammer j;
        if(!(in>>id>>j.x>>j.y>>j.z>>j.range>>j.bearing>>j.low>>j.high>>directional>>j.warmup)||!id||!std::isfinite(j.x)||!std::isfinite(j.y)||!std::isfinite(j.z)||!std::isfinite(j.range)||!std::isfinite(j.bearing)||!std::isfinite(j.warmup)||directional<0||directional>1||j.range<500||j.range>(directional?20000:10000)||j.bearing<0||j.bearing>=360||j.low<300||j.high>5120||j.low>j.high||j.warmup<0||j.warmup>1)throw std::runtime_error("Invalid jammer state");
        j.directional=directional!=0;j.updated=now();r.relay.jammer(id,j);return "OK";
    }
    if(op=="radio_paths")return r.relay.requestedPaths();
    if(op=="radio_path"){uint32_t sender=0,receiver=0;float penalty=0;in>>sender>>receiver>>penalty;if(!in)throw std::runtime_error("Invalid propagation path");float high=0;in>>high;if(!in)throw std::runtime_error("Invalid radio spectrum");r.relay.path(sender,receiver,penalty,high);return "OK";}
    if(op=="mounted_speaker"){uint32_t id=0;int enabled=0;if(!(in>>id>>enabled)||(enabled!=0&&enabled!=1))throw std::runtime_error("Invalid mounted speaker");uint32_t station=0;in>>station;r.relay.mounted(id,enabled!=0,station);return "OK";}
    if(op=="vehicle_radio"){
        uint32_t id=0;State s;int enabled=0;
        if(!(in>>id>>s.vehicle>>s.x>>s.y>>s.z>>enabled)||!std::isfinite(s.x)||!std::isfinite(s.y)||!std::isfinite(s.z))throw std::runtime_error("Invalid vehicle radio state");
        auto radio=readRadio(in,false);radio.active=enabled!=0;radio.speaker=true;
        s.active=radio.active;s.updated=now();s.cabin=0;s.exposed=true;
        r.relay.vehicleRadio(id,s,radio);return "OK";
    }
    if(op=="field_radio"){
        uint32_t id=0;State state;int speaker=0,exposed=0;
        if(!(in>>id>>state.vehicle>>state.x>>state.y>>state.z>>speaker>>state.cabin>>exposed)||!std::isfinite(state.x)||!std::isfinite(state.y)||!std::isfinite(state.z)||(speaker!=0&&speaker!=1)||state.cabin<0||state.cabin>4||(exposed!=0&&exposed!=1))throw std::runtime_error("Invalid field radio");
        auto radio=readRadio(in,false);state.updated=now();state.active=true;state.exposed=exposed!=0;
        r.relay.fieldRadio(id,state,radio,speaker!=0);return "OK";
    }
    if(op=="field_bind"){
        uint32_t id=0,sr=0,lr=0,handset=0;if(!(in>>id>>sr>>lr>>handset))throw std::runtime_error("Invalid field binding");
        r.relay.fieldBind(id,sr,lr,handset);return "OK";
    }
    if(op=="radio_speakers")return r.relay.speakerActivity();
    if(op=="radio_peer2"||op=="radio2"){
        uint32_t peer=0;int index=0,earP=0,earA=0,speaker=0;
        if(op=="radio_peer2")in>>peer;
        if(!(in>>index>>earP>>earA>>speaker)||index<0||index>1||earP<0||earP>2||earA<0||earA>2||speaker<0||speaker>1)throw std::runtime_error("Invalid radio routing");
        auto value=readRadio(in,op=="radio2");value.primaryEar=earP;value.additionalEar=earA;value.speaker=speaker!=0;
        if(op=="radio2")r.client.updateRadio(value,index);else r.relay.updateRadio(peer,value,index);return "OK";
    }
    if(op=="radio_peer"){uint32_t id=0;in>>id;r.relay.updateRadio(id,readRadio(in,false));return "OK";}
    if(op=="phone_peer"){uint32_t id=0,partner=0;if(!(in>>id>>partner))throw std::runtime_error("Invalid phone peer");r.relay.phone(id,partner);return "OK";}
    if(op=="phone"){uint32_t partner=0;if(!(in>>partner))throw std::runtime_error("Invalid phone state");r.client.phone(partner);return "OK";}
    if(op=="radio"){r.client.updateRadio(readRadio(in,true));return "OK";}
    if(op=="devices"){std::string type;in>>type;if(type!="input"&&type!="output")throw std::runtime_error("Invalid device list");return deviceOptions(type=="input");}
    if(op=="mouth")return r.client.mouth()?"1":"0";
    if(op=="status")return r.client.status();
    if(op=="radio_scan_status")return r.client.scanStatus();
    if(op=="radio_mix"){int slot,priority;float gain;if(!(in>>slot>>gain>>priority))throw std::runtime_error("Invalid radio mix");r.client.radioMix(slot,gain,priority);return "OK";}
    if(op=="radio_scan"||op=="radio_scan_peer"){
        uint32_t peer=0;if(op=="radio_scan_peer")in>>peer;int count=0;
        if(!(in>>count)||count<0||count>512)throw std::runtime_error("Invalid scan list");
        std::vector<ScanChannel> channels;
        for(int i=0;i<count;i++){ScanChannel c;if(!(in>>c.frequency>>c.code>>c.band)||c.band<0||c.band>1||c.code< -1||c.code>9999||c.frequency<(c.band?300:1000)||c.frequency>(c.band?999:5120))throw std::runtime_error("Invalid scan channel");channels.push_back(c);}
        if(op=="radio_scan_peer")r.relay.scan(peer,channels);else r.client.scan(channels);return "OK";
    }
    if(op=="radio_status")return r.client.radioStatus();
    if(op=="game_background_status")return r.client.gameBackgroundStatus();
    if(op=="game_background"){int open=0;float gain=0;if(!(in>>open>>gain)||open<0||open>1)throw std::runtime_error("Invalid game background arguments");r.client.gameBackground(open!=0,gain);return "OK";}
    if(op=="radio_hiss"){float value;if(!(in>>value))throw std::runtime_error("Missing radio hiss level");r.client.setRadioHiss(value);return "OK";}
    if(op=="sources")return r.client.sourceList();
    if(op=="route_hint"||op=="music_route_hint"){
        uint32_t emitter;RouteHint hint;if(!(in>>emitter>>hint.strength[0]>>hint.volume[0]>>hint.strength[1]>>hint.volume[1]>>hint.preferred)||!emitter||hint.preferred<1||hint.preferred>2)throw std::runtime_error("Invalid listener route");
        for(auto v:hint.strength)if(!std::isfinite(v)||v<0||v>3)throw std::runtime_error("Invalid route strength");for(auto v:hint.volume)if(!std::isfinite(v)||v<0||v>1)throw std::runtime_error("Invalid route gain");
        hint.updated=now();if(op=="route_hint")r.client.routeHint(emitter,hint);else r.musicClient.routeHint(emitter,hint);return "OK";
    }
    if(op=="occlusion"){uint32_t peer=0;float strength=0,muffling=0,volume=1;in>>peer>>strength>>muffling>>volume;if(!in||muffling<0||volume<0)throw std::runtime_error("Invalid obstruction arguments");r.client.occlusion(peer,strength,muffling,volume);return "OK";}
    if(op=="audio_underruns")return std::to_string(r.client.underruns());
    if(op=="audio_devices"){std::string inputChoice,outputChoice;in>>inputChoice>>outputChoice;if(!in)throw std::runtime_error("Two audio devices are required");r.client.selectDevices(inputChoice,outputChoice);return "OK";}
    if(op=="server_status")return r.relay.active()?"OK":"STOPPED";
    if(op=="debug_capture"){int enabled=0,slot=0,index=0;in>>enabled;in>>slot;in>>index;if(slot<0||slot>2)throw std::runtime_error("Invalid diagnostic slot");if(index<0||index>1)throw std::runtime_error("Invalid diagnostic radio");r.client.debugCapture(enabled!=0,slot,index);return "OK";}
    if(op=="debug_radio"){uint32_t id=0;int slot=0;in>>id>>slot;if(!in)throw std::runtime_error("Invalid radio diagnostic request");int index=0;in>>index;if(index<0||index>1)throw std::runtime_error("Invalid diagnostic radio");r.relay.debugRadio(id,slot,index);return "OK";}
    if(op=="debug"){uint32_t id=0;int enabled=0;in>>id>>enabled;State source;if(enabled)source=readState(in,false);r.relay.debug(id,enabled!=0,source);return "OK";}
    if(op=="stop"){r.stations.reset();r.client.stop();r.relay.stop();r.musicClient.stop();r.musicRelay.stop();return "OK";}
    if(op=="disconnect"){r.client.stop();r.musicClient.stop();return "OK";}
    if(op=="server"){int port=0;in>>port;if(!in||port<1024||port>65535)throw std::runtime_error("Invalid UDP port");r.relay.start(uint16_t(port));return "OK";}
    if(op=="grant"){uint32_t id=0;in>>id;if(!in||!id)throw std::runtime_error("Invalid peer");return r.relay.grant(id);}
    if(op=="revoke"){uint32_t id=0;in>>id;r.relay.revoke(id);r.musicRelay.revoke(id);return "OK";}
    if(op=="zeus_peer"||op=="zeus_client"){
        uint32_t id=0;ZeusListening z;int exposed=0,secondary=0;if(op=="zeus_peer")in>>id;
        in>>z.mode>>z.camera.x>>z.camera.y>>z.camera.z;
        if(op=="zeus_client")in>>z.camera.dx>>z.camera.dy>>z.camera.dz;
        in>>z.secondary.x>>z.secondary.y>>z.secondary.z;
        if(op=="zeus_client")in>>z.secondary.dx>>z.secondary.dy>>z.secondary.dz;
        in>>z.secondary.vehicle>>z.secondary.cabin>>exposed>>secondary;
        in>>z.monitorPeer>>z.monitorVehicle;
        if(!in||z.mode<0||z.mode>3||z.secondary.cabin<0||z.secondary.cabin>4||exposed<0||exposed>1||secondary<0||secondary>1)throw std::runtime_error("Invalid Zeus listener");
        for(auto v:{z.camera.x,z.camera.y,z.camera.z,z.camera.dx,z.camera.dy,z.camera.dz,z.secondary.x,z.secondary.y,z.secondary.z,z.secondary.dx,z.secondary.dy,z.secondary.dz})if(!std::isfinite(v)||std::abs(v)>1000000)throw std::runtime_error("Invalid Zeus position");
        readIntercom(in,z.secondary);
        z.secondary.exposed=exposed!=0;z.hasSecondary=secondary!=0;z.updated=now();z.camera.active=z.secondary.active=true;z.camera.updated=z.secondary.updated=z.updated;
        if(op=="zeus_peer"){r.relay.zeus(id,z);r.musicRelay.zeus(id,z);}else{r.client.zeus(z);r.musicClient.zeus(z);}return "OK";
    }
    if(op=="peer"){uint32_t id=0;in>>id;auto state=readState(in,false);r.relay.update(id,state);r.musicRelay.update(id,state);return "OK";}
    if(op=="state"){auto state=readState(in,true);r.client.update(state);r.musicClient.update(state);return "OK";}
    if(op=="connect"){std::string host,secret,inputDevice="default",outputDevice="default";int port=0;uint32_t id=0;in>>host>>port>>id>>secret;if(!in||!id||port<1024||port>65535)throw std::runtime_error("Invalid connection arguments");in>>inputDevice>>outputDevice;r.client.start(host,uint16_t(port),id,secret,true,inputDevice,outputDevice);return "OK";}
    return "ERROR Unknown command";
}
}
extern "C" __declspec(dllexport) void __stdcall RVExtensionVersion(char* output,int size){if(size>0)strncpy_s(output,size,"Fieldlink voice protocol 5",_TRUNCATE);}
extern "C" __declspec(dllexport) void __stdcall RVExtension(char* output,int size,const char* input){
    if(size<=0)return;
    // Prevent unload while worker threads are running. Mission end explicitly stops them.
    HMODULE module=nullptr;GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_PIN,reinterpret_cast<LPCWSTR>(&RVExtension),&module);
    try{auto result=fieldlink::command(input);strncpy_s(output,size,result.c_str(),_TRUNCATE);}
    catch(const std::exception& ex){auto result=std::string("ERROR ")+ex.what();strncpy_s(output,size,result.c_str(),_TRUNCATE);}
}
