// No microphone access: synthetic frames exercise the encrypted relay and spatial math.
#include "fieldlink.cc"
#include <iostream>
static void require(bool pass,const char* message){if(!pass)throw std::runtime_error(message);}
#include "../../speaker/native/music_tests.hpp"
int main(int argc,char** argv){
    using namespace fieldlink;
    try {
        runtime();
        if(argc>2&&std::string(argv[1])=="--music"){testMusic(argv[2]);return 0;}
        if(argc>1&&std::string(argv[1])=="--playback-probe"){
            ComScope com;Playback playback;playback.open("default");
            std::array<int16_t,samples*2> silence{};
            auto end=now()+3000;
            while(now()<end){
                for(int fill=0;playback.queued()<6&&fill<8;fill++)playback.append(silence);
                playback.pump();playback.wait();
            }
            auto gaps=playback.underrunCount();playback.close();
            std::cout<<"WASAPI silent playback probe: "<<gaps<<" buffer underruns over 3 seconds. No microphone opened.\n";
            require(gaps==0,"Playback engine buffer ran empty");return 0;
        }
        {
            IntelAudio recording, listener;
            std::array<int16_t,samples> tone{};
            for(int i=0;i<samples;i++)tone[i]=int16_t(9000*std::sin(i*.2));
            require(!recording.capture(tone),"Intel captured before explicit start");
            recording.begin();for(int i=0;i<1501;i++)recording.capture(tone);
            require(recording.finish()==120,"Intel duration cap failed");
            require(!recording.capture(tone),"Intel capture continued after stop");
            for(size_t i=0;i<120;i++){auto chunk=recording.read(i);require(chunk.size()==8000,"Intel chunk length");listener.load(i,chunk);}
            bool rejected=false;try{listener.load(1,"80");}catch(...){rejected=true;}require(rejected,"Out of order recording accepted");
            rejected=false;try{listener.load(0,"zz");}catch(...){rejected=true;}require(rejected,"Malformed recording accepted");
            listener.play();std::array<float,samples*2> sum{};listener.mix(sum);
            require(std::any_of(sum.begin(),sum.end(),[](float v){return std::abs(v)>1;}),"Intel playback silent");
            listener.stop();sum.fill(0);listener.mix(sum);require(std::all_of(sum.begin(),sum.end(),[](float v){return v==0;}),"Intel stop failed");
            recording.reset();require(recording.finish()==0,"Intel reset kept old recording");
            std::cout<<"PASS: intel recording opt-in, 30-second cap, bounded chunk transfer, invalid encoding/order rejection, radio playback and stop. No microphone opened.\n";
        }
        {
            State foot,car,armor,air;car.vehicle="1:2";car.cabin=1;car.exposed=false;
            armor=car;armor.cabin=2;air=car;air.cabin=3;
            require(vehiclePath(armor,foot).blocked&&vehiclePath(foot,armor).blocked,"Armor boundary leaked");
            armor.exposed=true;require(!vehiclePath(armor,foot).blocked,"Turned-out armor blocked");
            air.exposed=true;require(vehiclePath(air,foot).blocked,"Aircraft exposed seat leaked");
            air.cabin=4;require(!vehiclePath(air,foot).blocked&&!vehiclePath(foot,air).blocked,"Open helicopter boundary blocked");
            State openMate=air;require(vehiclePath(air,openMate).intercom,"Open helicopter lost intercom");
            State mate=armor;mate.x=50;require(vehiclePath(armor,mate).intercom,"Shared armor lacks intercom");
            mate.vehicle="1:3";mate.exposed=false;require(vehiclePath(armor,mate).blocked,"Separate armor cabins connected");
            mate=car;require(vehiclePath(car,mate).shared&&!vehiclePath(car,mate).intercom,"Car cabin is not clear");
            foot.x=1;require(vehiclePath(car,foot).loss==0,"Near-seat speech muffled");
            foot.x=2.25f;require(std::abs(vehiclePath(car,foot).loss-.5f)<.001f,"Doorway fade not gradual");
            foot.x=4;require(vehiclePath(car,foot).loss==1,"Distant cabin not muffled");
            car.cabin=0;require(vehiclePath(car,foot).loss==0,"Open buggy muffled");
            std::istringstream input("0 0 0 20 1 1 1 1 1:2 2 0");auto parsed=readState(input,false);
            require(parsed.vehicle=="1:2"&&parsed.cabin==2&&!parsed.exposed,"Vehicle state bridge parsing failed");
            IntercomFilter filter;Frame f;std::array<float,samples*2> out{};
            for(int i=0;i<samples;i++)f.pcm[i]=int16_t(6000*std::sin(i*.2));filter.mix(f,out);
            float energy=0;for(int i=0;i<samples;i++){require(std::isfinite(out[i*2])&&out[i*2]==out[i*2+1],"Intercom stereo/filter invalid");energy+=std::abs(out[i*2]);}
            require(energy>1000,"Intercom silent");
        }
        {
            Jammer j;j.warmup=1;j.range=5000;
            require(jammerLoss(j,-6000,0,6000,0,1110)==1,"Omni failed to block crossing path");
            require(jammerLoss(j,0,5001,100,5001,1110)==0,"Omni exceeded selected radius");
            require(jammerLoss(j,0,5000,0,5000,1110)==1,"Omni core boundary faded early");
            j.low=300;j.high=999;require(jammerLoss(j,0,0,100,0,1110)==0,"LR preset jammed short band");
            require(jammerLoss(j,0,0,100,0,999)==1,"LR upper endpoint escaped jamming");
            j.high=5120;j.range=10000;
            require(std::abs(jammerLoss(j,7500,0,8000,0,1110)-.5f)<.001f,"Omni outer falloff wrong");
            j.range=500;j.warmup=.5f;
            require(jammerLoss(j,251,0,300,0,1110)==0,"Warmup field expanded too far");
            require(jammerLoss(j,100,0,200,0,1110)==.5f,"Warmup strength failed");
            j.warmup=1;j.range=20000;j.directional=true;
            require(jammerLoss(j,0,100,0,9000,1110)==1,"Directional core failed");
            require(jammerLoss(j,0,-100,0,-50,1110)==0,"Directional cone leaked behind jammer");
            require(jammerLoss(j,1200,100,1200,19000,1110)==0,"Directional cone exceeded width");
            require(jammerLoss(j,-2000,5000,2000,5000,1110)==0,"Perpendicular crossing was blocked");
            require(std::abs(jammerLoss(j,0,15000,0,17000,1110)-.5f)<.001f,"Directional outer falloff wrong");
            for(float angle:{75.f,90.f,105.f}){
                float dx=2000*std::sin(angle*3.14159265359f/180),dy=2000*std::cos(angle*3.14159265359f/180);
                require(jammerLoss(j,-dx,5000-dy,dx,5000+dy,1110)<.0001f,"Perpendicular tolerance failed");
            }
            j.bearing=90;require(jammerLoss(j,100,0,9000,0,1110)==1,"Rotated directional cone failed");
            j.warmup=0;require(jammerLoss(j,100,0,9000,0,1110)==0,"Stopped jammer stayed active");
            for(const auto* invalid:{"jammer 1 0 0 499 0 300 5120 0 1","jammer 1 0 0 10001 0 300 5120 0 1","jammer 1 0 0 20001 0 300 5120 1 1","jammer 1 0 0 5000 0 5120 300 0 1","jammer 1 0 0 5000 0 300 5120 0 2"}){
                bool refused=false;try{command(invalid);}catch(...){refused=true;}require(refused,"Malformed jammer bridge accepted");
            }
            for(const auto* invalid:{"999 -1 1110 -1 0.7 1 5000 5120","1000 -1 999 -1 0.7 1 5000 5120"}){
                bool refused=false;try{std::istringstream input(invalid);readRadio(input,false);}catch(...){refused=true;}require(refused,"Short-range lower limit bypassed");
            }
        }
        ClipBuffer clip;
        // Simulate coalesced capture/UDP batches: every frame must keep its own sample slot.
        for(uint64_t i=0;i<debugFrames;i++){
            Frame frame;frame.audioSequence=100+i;
            for(int j=0;j<samples;j++)frame.pcm[j]=int16_t(12000*std::sin((i*samples+j)*2*3.141592653589793*440/sampleRate));
            clip.insert(frame);
        }
        for(uint64_t i=0;i<debugFrames;i++){
            require(clip.frames[i].audioSequence==100+i,"Batched recording overwrote an audio frame");
            for(int j=0;j<samples;j++)require(clip.frames[i].pcm[j]==int16_t(12000*std::sin((i*samples+j)*2*3.141592653589793*440/sampleRate)),"Recorded waveform changed");
        }
        MediaClock clock;std::vector<uint64_t> delivered;
        for(uint64_t elapsed=0;elapsed<5000;elapsed+=31){auto due=clock.due(elapsed);delivered.insert(delivered.end(),due.begin(),due.end());}
        auto tail=clock.due(4999);delivered.insert(delivered.end(),tail.begin(),tail.end());
        require(delivered.size()==250,"Jittered replay clock dropped audio frames");
        for(size_t i=0;i<delivered.size();i++)require(delivered[i]==i,"Jittered replay clock reordered audio");
        std::array<unsigned char,32> raw{};random(raw.data(),raw.size());Key key(raw);
        Header h;h.id=7;h.type=1;h.sequence=1;Frame f;f.pcm[0]=1234;
        auto wire=key.seal(h,f);Header decoded;Frame plaintext;
        require(key.open(wire,decoded,plaintext)&&plaintext.pcm[0]==1234,"AES-GCM round trip failed");
        wire.back()^=1;require(!key.open(wire,decoded,plaintext),"Tampered packet accepted");
        State listener;listener.active=true;Frame source;source.x=5;source.range=20;
        require(std::abs(20*obstructionRange(1)-6)<.001f,"Normal speech direct region changed unexpectedly");
        require(std::abs(90*obstructionRange(1)-27)<.001f,"Shouting direct region changed unexpectedly");
        require(obstructionRange(2)<obstructionRange(1)&&obstructionRange(3)>=.08f,"Multiple-barrier range model failed");
        require(90*obstructionRange(.35f)>59&&90*obstructionRange(.35f)<60,"Outdoor direct region changed unexpectedly");
        for(float barrier: {0.f,.35f,1.f,2.f,3.f}){
            float previousGain=1;
            for(int step=0;step<=900;step++){
                float d=step*.1f,gain=acousticGain(d,90,barrier);
                require(gain<=previousGain+.000001f,"Distance attenuation is not monotonic");
                if(d<90)require(gain>0,"Geometry introduced a hard indoor cutoff");
                require(previousGain-gain<.025f,"Distance attenuation has a discontinuity");
                previousGain=gain;
            }
            require(acousticGain(90,90,barrier)==0&&acousticGain(91,90,barrier)==0,"Maximum voice range was bypassed");
        }
        require(acousticGain(20,90,3)>.05f,"Nearby shouting was lost behind multiple surfaces");
        auto radioEnergy=[](float frequency){
            RadioFilter filter;double energy=0;
            for(int i=0;i<sampleRate;i++){
                float v=filter.process(2000.f*std::sin(6.283185307f*frequency*i/sampleRate));
                require(std::isfinite(v)&&std::abs(v)<=14000,"Radio filter produced invalid output");
                if(i>sampleRate/2)energy+=v*v;
            }return energy;
        };
        double radioMid=radioEnergy(1000);
        require(radioEnergy(80)<radioMid*.15&&radioEnergy(6000)<radioMid*.3,"Radio filter failed to limit voice bandwidth");
        require(radioEnergy(4000)<radioMid*.12,"Radio output retains excessive clear-voice treble");
        require(radioEnergy(500)>radioEnergy(2400),"Resonant radio midrange is missing");
        RadioFilter stressedRadio;
        for(int i=0;i<sampleRate;i++){
            float v=stressedRadio.process((i%2?1.f:-1.f)*32767.f);
            require(std::isfinite(v)&&std::abs(v)<=14000,"Compressed radio path became unstable at full scale");
        }
        RadioFilter silentRadio;Frame silentFrame;silentFrame.pcm.fill(0);std::array<float,samples*2> silentMix{};
        silentRadio.mix(silentFrame,1,silentMix);
        require(std::all_of(silentMix.begin(),silentMix.end(),[](float v){return v==0;}),"Radio filter adds noise to silence");
        for(bool remoteCue:{false,true})for(bool startCue:{false,true}){
            RadioCues cues;cues.push(startCue,remoteCue);double energy=0;
            require(cues.pending.front().data==(remoteCue?(startCue?radio_cues::receiverStart.data():radio_cues::receiverEnd.data()):(startCue?radio_cues::senderStart.data():radio_cues::senderEnd.data())),"Incorrect sender/receiver cue selection");
            for(int block=0;block<20;block++){
                std::array<float,samples*2> mixed{};cues.mix(.7f,mixed);
                for(int i=0;i<samples;i++){require(std::isfinite(mixed[i*2])&&mixed[i*2]==mixed[i*2+1]&&std::abs(mixed[i*2])<12000,"Invalid radio cue");energy+=mixed[i*2]*mixed[i*2];}
            }
            require(energy>0&&cues.pending.empty(),"Radio cue missing or did not end");
        }
        ConnectionCue connectionCue;
        connectionCue.update(false);require(!connectionCue.pending(),"Disconnected startup emitted a tone");
        for(bool ready:{true,false}){
            connectionCue.update(ready);require(connectionCue.pending(),"Connection transition missed its tone");
            std::array<float,samples*2> firstBlock{};connectionCue.mix(firstBlock);
            int cursor=connectionCue.position;connectionCue.update(ready);
            require(connectionCue.position==cursor,"Steady connection restarted its melody");
            double energy=0;
            for(int block=0;block<30;block++){
                std::array<float,samples*2> mixed{};connectionCue.mix(mixed);
                for(float v:mixed){require(std::isfinite(v)&&std::abs(v)<6000,"Connection tone clipped");energy+=v*v;}
            }
            require(energy>0&&!connectionCue.pending(),"Connection melody missing or endless");
        }
        RadioFilter bypass;Frame clearRadio;clearRadio.pcm.fill(4000);
        std::array<float,samples*2> bypassMix{};bypass.mix(clearRadio,.7f,bypassMix,false);
        require(std::abs(bypassMix[600]-4000*.7f*.70710678f)<.01f,"Client radio bypass did not restore clear PCM");
        bypassMix.fill(0);bypass.mix(clearRadio,0,bypassMix,false);
        require(std::all_of(bypassMix.begin(),bypassMix.end(),[](float v){return v==0;}),"Bypass ignored radio volume");
        std::istringstream disabledProcessing("1110 -1 1111 -1 0.7 1 0 0");
        require(!readRadio(disabledProcessing,true).voiceEffects,"Client-only processing option did not reach native state");
        std::istringstream longRangeProfile("1110 -1 1111 -1 0.7 1 20000");
        require(readRadio(longRangeProfile,false).nominalRange==20000,"Server long-range profile was lost");
        std::istringstream customBackpackProfile("1110 -1 1111 -1 0.7 1 12000");
        require(readRadio(customBackpackProfile,false).nominalRange==12000,"Configured backpack range was lost");
        std::istringstream longRangeBand("300 -1 999 -1 0.7 1 20000 999");
        auto lrBand=readRadio(longRangeBand,false);
        require(lrBand.primary==300&&lrBand.additional==999,"Long-range tuning endpoints rejected");
        for(const auto* state:{"299 -1 900 -1 0.7 1 20000 999","300 -1 1000 -1 0.7 1 20000 999","1110 -1 301 -1 0.7 1 12000 999"}){
            bool refused=false;try{std::istringstream value(state);readRadio(value,false);}catch(...){refused=true;}
            require(refused,"Out-of-band long-range tuning accepted");
        }
        std::istringstream shortRangeBand("1110 -1 5120 -1 0.7 1 5000 5120");
        require(readRadio(shortRangeBand,false).additional==5120,"Short-range band was restricted by long-range limits");
        std::istringstream handheldProfile("1110 -1 1111 -1 0.7 1");
        require(readRadio(handheldProfile,false).nominalRange==5000,"Default handheld profile changed");
        for(float range:{50.f,500.f,2000.f,10000.f,80000.f,160000.f,400000.f}){
            std::istringstream profile("300 -1 301 -1 0.7 1 "+std::to_string(range)+" 999");
            require(readRadio(profile,false).nominalRange==range,"Per-type scaled range rejected by server bridge");
        }
        for(float range:{49.f,400001.f}){
            bool rejected=false;try{std::istringstream profile("300 -1 301 -1 0.7 1 "+std::to_string(range));readRadio(profile,false);}catch(...){rejected=true;}
            require(rejected,"Scaled range bridge bounds not enforced");
        }

        std::istringstream clientRangeOverride("1110 -1 1111 -1 0.7 1 0 1 20000");
        require(readRadio(clientRangeOverride,true).nominalRange==5000,"Client acquired long range without server authorization");
        bool invalidProfileRejected=false;
        try{std::istringstream badRange("1110 -1 1111 -1 0.7 1 999999");readRadio(badRange,false);}catch(...){invalidProfileRejected=true;}
        require(invalidProfileRejected,"Unbounded radio range profile accepted");
        std::istringstream frequencyBounds("300 0 5120 9999 0.7 1 0 1");
        auto boundedRadio=readRadio(frequencyBounds,true);
        require(boundedRadio.primary==300&&boundedRadio.additional==5120,"Radio tuning endpoints rejected");
        for(const auto* invalid:{"299 -1 1110 -1 0.7 1 0 1","5121 -1 1110 -1 0.7 1 0 1","1110 -1 9999 -1 0.7 1 0 1"}){
            bool refused=false;try{std::istringstream value(invalid);readRadio(value,true);}catch(...){refused=true;}
            require(refused,"Out-of-band radio tuning accepted");
        }
        RadioState radioA,radioB;radioA.active=radioB.active=true;
        require(radioMatch(radioA,radioB,1)&&radioMatch(radioA,radioB,2),"Primary/additional matching failed");
        radioB.primary=5000;radioB.additional=5001;
        require(!radioMatch(radioA,radioB,1),"Unrelated channel received radio audio");
        radioB.additional=1110;radioB.additionalCode=0;
        require(!radioMatch(radioA,radioB,1),"Unprotected radio entered a protected channel");
        radioA.primaryCode=0;require(radioMatch(radioA,radioB,1),"Code 0000 was not valid");
        radioB.additionalCode=9999;require(!radioMatch(radioA,radioB,1),"Mismatched code received audio");
        radioA.primaryCode=9999;require(radioMatch(radioA,radioB,1),"Code 9999 was not valid");
        radioB.active=false;require(!radioMatch(radioA,radioB,1),"Unequipped radio received audio");
        auto toneEnergy=[&](float frequency,float barrier,float distance,float muffling=-1,float volume=-1){
            AcousticFilter filter;Frame tone;tone.range=20;tone.x=distance;double energy=0;
            for(int block=0;block<60;block++){
                for(int i=0;i<samples;i++)tone.pcm[i]=int16_t(10000*std::sin(6.283185307*frequency*(block*samples+i)/sampleRate));
                std::array<float,samples*2> mixed{};filter.mix(listener,tone,barrier,mixed,muffling,volume);
                if(block>=20)for(float v:mixed){require(std::isfinite(v),"Acoustic filter generated a nonfinite sample");energy+=double(v)*v;}
            }
            return energy;
        };
        double lowLoss=toneEnergy(300,1,0)/toneEnergy(300,0,0);
        double highLoss=toneEnergy(4000,1,0)/toneEnergy(4000,0,0);
        require(lowLoss>.2&&highLoss<lowLoss*.15,"Barrier did not muffle high frequencies while preserving low speech energy");
        require(toneEnergy(300,1,7)>0&&toneEnergy(300,1,7)<toneEnergy(300,0,7),"Muffled transmission missing beyond the direct region");
        require(toneEnergy(300,.35f,10)>toneEnergy(300,2,10)&&toneEnergy(300,2,10)>0,"Indoor/outdoor transmission balance failed");
        require(toneEnergy(300,.35f,10)<toneEnergy(300,0,10),"Outdoor obstruction failed to quiet speech");
        double outdoorLow=toneEnergy(300,.35f,10,1,.55f);
        double outdoorHigh=toneEnergy(4000,.35f,10,1,.55f);
        require(outdoorLow>0&&outdoorLow<toneEnergy(300,.35f,10)*.5,"Independent outdoor volume control failed");
        require(outdoorHigh<outdoorLow*.15,"Outdoor muffling still leaves excessive unfiltered speech");
        require(toneEnergy(300,.35f,14,1,.55f)>0&&toneEnergy(300,.35f,20,1,.55f)==0,"Muffled tail or maximum range failed");
        AcousticFilter clearFilter;Frame dry;dry.range=20;dry.pcm.fill(1000);
        std::array<float,samples*2> dryMix{};clearFilter.mix(listener,dry,0,dryMix);dryMix.fill(0);clearFilter.mix(listener,dry,0,dryMix);
        require(std::abs(dryMix[200]-1000*std::sqrt(.5f))<.01f,"Unobstructed speech was altered by the filter");
        AcousticFilter transition;Frame loud; loud.range=20;loud.pcm.fill(12000);
        float previous=0,maxJump=0;
        for(int block=0;block<60;block++){
            std::array<float,samples*2> mixed{};transition.mix(listener,loud,block<20||block>=40?0.f:2.f,mixed);
            for(int i=0;i<samples;i++){maxJump=std::max(maxJump,std::abs(mixed[i*2]-previous));previous=mixed[i*2];}
        }
        require(maxJump<100,"Obstruction transition introduced an abrupt audio step");
        auto [left,right]=gains(listener,source);require(right>left,"Right-hand speaker did not pan right");
        source.x=-5;auto swapped=gains(listener,source);require(swapped.first>swapped.second,"Left-hand speaker did not pan left");
        source.x=20;require(gains(listener,source)==std::pair<float,float>{0.f,0.f},"Range cutoff failed");
        require(radioQuality(100,0,5000)==1&&radioQuality(5000,0,5000)==0,"Arcade distance envelope failed");
        require(radioQuality(2000,1000,5000)>radioQuality(2000,2500,5000),"Environmental penalty failed to weaken signal");
        Frame pristine;pristine.pcm.fill(3000);pristine.audioSequence=100;
        Frame changed=pristine;degradeRadio(changed,1,123);
        require(changed.pcm==pristine.pcm,"Strong radio signal changed PCM");
        degradeRadio(changed,.2f,123);require(changed.pcm!=pristine.pcm,"Weak radio signal lacked degradation");
        std::istringstream medicState("0 0 0 90 1 1 1 0");auto medic=readState(medicState,false);
        require(medic.hearing&&medic.proximityTransmit&&!medic.radioTransmit,"Medic window policy parsing failed");
        Relay relay;uint16_t port=0;
        for(int attempt=0;attempt<20;attempt++){try{port=uint16_t(22000+GetCurrentProcessId()%20000+attempt);relay.start(port);break;}catch(...){port=0;}}
        require(port!=0,"No test UDP port available");
        relay.model(0,5000);
        Key first(unhex(relay.grant(10))),second(unhex(relay.grant(20)));
        SOCKET a=socketAt(0),b=socketAt(0);sockaddr_in endpoint{};endpoint.sin_family=AF_INET;endpoint.sin_port=htons(port);inet_pton(AF_INET,"127.0.0.1",&endpoint.sin_addr);
        State one;one.active=true;one.updated=now();one.range=20;State two=one;two.x=5;
        relay.update(10,one);relay.update(20,two);
        Header hello;hello.id=10;hello.sequence=1;send(a,endpoint,first.seal(hello,Frame{}));hello.id=20;send(b,endpoint,second.seal(hello,Frame{}));
        auto waitPacket=[&](SOCKET socket,Key& k,uint32_t type,int timeout){auto end=now()+timeout;while(now()<end){Bytes bytes;sockaddr_in from{};Header got;Frame body;if(receive(socket,bytes,from)&&k.open(bytes,got,body)&&got.type==type)return true;std::this_thread::sleep_for(std::chrono::milliseconds(2));}return false;};
        require(waitPacket(a,first,2,1000)&&waitPacket(b,second,2,1000),"Authenticated registration failed");
        Header voice;voice.id=10;voice.type=1;voice.sequence=2;Frame speech;speech.pcm.fill(2000);
        auto voicePacket=first.seal(voice,speech);send(a,endpoint,voicePacket);
        require(waitPacket(b,second,1,1000),"In-range voice relay failed");
        two.hearing=false;two.updated=now();relay.update(20,two);
        voice.sequence=3;send(a,endpoint,first.seal(voice,speech));require(!waitPacket(b,second,1,80),"Server hearing restriction was bypassed");
        two.hearing=true;two.updated=now();relay.update(20,two);
        one.proximityTransmit=false;one.updated=now();relay.update(10,one);
        voice.sequence=4;send(a,endpoint,first.seal(voice,speech));require(!waitPacket(b,second,1,80),"Server proximity transmit restriction was bypassed");
        one.proximityTransmit=true;one.updated=now();relay.update(10,one);
        send(a,endpoint,voicePacket);require(!waitPacket(b,second,1,80),"Replay was accepted");
        two.x=21;two.updated=now();relay.update(20,two);voice.sequence=5;send(a,endpoint,first.seal(voice,speech));
        require(!waitPacket(b,second,1,80),"Out-of-range voice leaked");
        two.x=5;two.active=false;two.updated=now();relay.update(20,two);voice.sequence=6;send(a,endpoint,first.seal(voice,speech));
        require(!waitPacket(b,second,1,80),"Inactive listener received voice");
        two.active=true;two.updated=now();relay.update(20,two);relay.revoke(10);voice.sequence=7;send(a,endpoint,first.seal(voice,speech));
        require(!waitPacket(b,second,1,80),"Revoked sender received access");
        Client nativeClient;auto clientSecret=relay.grant(30);
        nativeClient.start("127.0.0.1",port,30,clientSecret,false);
        State listenerState;listenerState.active=true;listenerState.x=6;listenerState.updated=now();
        nativeClient.update(listenerState);relay.update(30,listenerState);
        auto deadline=now()+1000;while(!nativeClient.connected()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.connected(),"Native client handshake failed");
        two.updated=now();relay.update(20,two);
        voice.id=20;voice.sequence=2;send(b,endpoint,second.seal(voice,speech));
        deadline=now()+500;while(!nativeClient.rx()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.rx()==1,"Native client receive failed");
        require(nativeClient.sourceList().find("[\"20\",5,0,0,false,\"20\"]")!=std::string::npos,"Authenticated source was not exposed for geometry checks");
        require(nativeClient.obstruction(20)<0,"Unchecked source could play without geometry");
        nativeClient.occlusion(20,1);require(nativeClient.obstruction(20)==1,"Geometry result did not reach native playback");
        nativeClient.occlusion(20,.35f,1,.55f);
        require(nativeClient.acousticPath(20)==std::array<float,3>{.35f,1,.55f},"Independent acoustic parameters were not retained");
        bool rejected=false;try{nativeClient.occlusion(20,std::nanf(""));}catch(...){rejected=true;}
        require(rejected,"Nonfinite obstruction accepted");
        nativeClient.stop();require(!nativeClient.connected(),"Client did not stop");
        require(nativeClient.sourceList()=="[]"&&nativeClient.obstruction(20)<0,"Disconnect retained stale acoustic state");
        // Exercise actual authenticated packets on an independent sender/listener pair.
        Key radioSender(unhex(relay.grant(60))),radioReceiver(unhex(relay.grant(61)));
        SOCKET radioSocketA=socketAt(0),radioSocketB=socketAt(0);
        State radioPositionA=one,radioPositionB=one;radioPositionB.x=4000;
        RadioState txRadio,rxRadio;txRadio.active=rxRadio.active=true;
        uint64_t radioListenerHeartbeat=1;
        txRadio.primary=1110;txRadio.additional=1111;rxRadio.primary=1111;rxRadio.additional=5000;
        auto refreshRadio=[&](){
            radioPositionA.updated=radioPositionB.updated=txRadio.updated=rxRadio.updated=now();
            relay.update(60,radioPositionA);relay.update(61,radioPositionB);relay.updateRadio(60,txRadio);relay.updateRadio(61,rxRadio);
            Header listenerHeartbeat;listenerHeartbeat.id=61;listenerHeartbeat.sequence=++radioListenerHeartbeat;
            send(radioSocketB,endpoint,radioReceiver.seal(listenerHeartbeat,Frame{}));
        };
        refreshRadio();
        Header radioHello;radioHello.id=60;radioHello.sequence=1;send(radioSocketA,endpoint,radioSender.seal(radioHello,Frame{}));
        radioHello.id=61;send(radioSocketB,endpoint,radioReceiver.seal(radioHello,Frame{}));
        require(waitPacket(radioSocketA,radioSender,2,1000)&&waitPacket(radioSocketB,radioReceiver,2,1000),"Radio test handshake failed");
        Header radioVoice;radioVoice.id=60;radioVoice.sequence=1;
        auto sendRadio=[&](uint32_t type){refreshRadio();radioVoice.type=type;radioVoice.sequence++;send(radioSocketA,endpoint,radioSender.seal(radioVoice,speech));};
        sendRadio(4);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Primary audio reached an additional-only channel match");
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Additional channel failed at four kilometres");
        Jammer liveJam;liveJam.x=2000;liveJam.range=500;liveJam.warmup=1;liveJam.updated=now();relay.jammer(1,liveJam);
        sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,80),"Live jammer failed to block authenticated radio");
        liveJam.high=999;liveJam.updated=now();relay.jammer(1,liveJam);
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Band selection blocked unrelated channel");
        liveJam.high=5120;liveJam.warmup=0;relay.jammer(1,liveJam);
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Stopping jammer did not restore radio");
        rxRadio.primaryCode=42;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Code protection was bypassed");
        txRadio.additionalCode=42;sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Matching protected channel failed");
        radioPositionA.radioTransmit=false;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Medic call window allowed radio transmission");
        radioPositionA.radioTransmit=true;
        relay.model(1,5000);sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Missing terrain path bypassed enforcement");
        require(relay.requestedPaths().find("\"60\",\"61\"")!=std::string::npos,"Terrain path was not requested");
        relay.path(60,61,2000);sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Blocked radio path leaked audio");
        relay.model(1,5000,"clear");relay.path(60,61,0);sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Clear terrain path failed");
        relay.model(0,5000);sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Arcade mode failed to bypass environmental path checks");
        radioPositionB.x=5000;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Five-kilometre radio boundary failed");
        txRadio.nominalRange=20000;radioPositionB.x=15000;sendRadio(5);
        require(waitPacket(radioSocketB,radioReceiver,4,500),"Long-range transmitter failed at fifteen kilometres");
        txRadio.nominalRange=5000;sendRadio(5);
        require(!waitPacket(radioSocketB,radioReceiver,4,60),"Short-range transmitter inherited long-range reach");
        txRadio.nominalRange=20000;radioPositionB.x=20000;sendRadio(5);
        require(!waitPacket(radioSocketB,radioReceiver,4,60),"Long-range twenty-kilometre limit failed");
        radioPositionB.x=15000;relay.model(1,5000,"long range");sendRadio(5);
        require(!waitPacket(radioSocketB,radioReceiver,4,60),"Long range bypassed missing terrain path");
        require(relay.requestedPaths().find("\"60\",\"61\"")!=std::string::npos,"Long-range path was not requested beyond handheld range");
        relay.path(60,61,0);sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Clear long-range terrain path failed");
        relay.model(1,5000,"long range blocked");relay.path(60,61,6000);sendRadio(5);
        require(!waitPacket(radioSocketB,radioReceiver,4,60),"Long range bypassed terrain loss");
        relay.model(0,5000);txRadio.nominalRange=5000;
        radioPositionB.x=4000;txRadio.active=false;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Radio transmitted after inventory removal");
        txRadio.active=true;rxRadio.active=false;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Radio received after inventory removal");
        sendRadio(6);require(!waitPacket(radioSocketB,radioReceiver,6,60),"Phone audio leaked before accepting a call");
        relay.phone(60,61);sendRadio(6);require(!waitPacket(radioSocketB,radioReceiver,6,60),"One-sided call permission leaked audio");
        relay.phone(61,60);radioPositionB.x=100000;sendRadio(6);
        require(waitPacket(radioSocketB,radioReceiver,6,500),"Accepted private phone audio did not reach partner independently of radio range");
        radioPositionA.radioTransmit=false;sendRadio(6);
        require(!waitPacket(radioSocketB,radioReceiver,6,60),"Unconscious transmit restriction leaked phone audio");
        radioPositionA.radioTransmit=true;relay.phone(61,0);sendRadio(6);
        require(!waitPacket(radioSocketB,radioReceiver,6,60),"Phone audio survived hang-up");
        relay.phone(60,0);
        auto phoneSecret=relay.grant(62);
        State phoneState=one;phoneState.updated=now();relay.update(62,phoneState);
        nativeClient.start("127.0.0.1",port,62,phoneSecret,false);
        nativeClient.update(phoneState);nativeClient.phone(60);
        deadline=now()+1000;while(!nativeClient.connected()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.connected(),"Phone client handshake failed");
        relay.phone(60,62);relay.phone(62,60);sendRadio(6);
        deadline=now()+500;while(!nativeClient.rx()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.rx()==1,"Native phone receive path failed");
        require(nativeClient.sourceList()=="[]","Phone voice incorrectly entered proximity occlusion");
        nativeClient.phone(0);sendRadio(6);std::this_thread::sleep_for(std::chrono::milliseconds(60));
        require(nativeClient.rx()==1,"Client accepted call audio after local hang-up");
        nativeClient.stop();relay.phone(60,0);relay.revoke(62);
        closesocket(radioSocketA);closesocket(radioSocketB);relay.revoke(60);relay.revoke(61);
        for(bool remote:{false,true})for(bool start:{false,true}){
            RadioCues longCue;longCue.push(start,remote,2,.5f,true);
            const int16_t* expected=remote?(start?radio_cues::longReceiverStart.data():radio_cues::longReceiverEnd.data()):(start?radio_cues::longSenderStart.data():radio_cues::longSenderEnd.data());
            require(longCue.pending.front().data==expected,"Incorrect long-range cue bank");
            std::array<float,samples*2> mix{};longCue.mix(1,mix);double energy=0;
            for(int i=0;i<samples;i++){require(mix[2*i]==0,"Long-range cue leaked into other ear");energy+=std::abs(mix[2*i+1]);}
            require(energy>0,"Long-range cue was silent");
        }
        // Two independent receiving banks, then authenticated speaker delivery to non-radio listeners.
        {
            Key txKey(unhex(relay.grant(70))),rxKey(unhex(relay.grant(71))),nearKey(unhex(relay.grant(72)));
            SOCKET txSock=socketAt(0),rxSock=socketAt(0),nearSock=socketAt(0);
            State txPos=one,rxPos=one,nearPos=one;txPos.x=0;rxPos.x=1000;nearPos.x=1005;
            RadioState shortTx,longTx,shortRx,longRx;shortTx.active=longTx.active=shortRx.active=longRx.active=true;
            shortTx.primary=shortRx.primary=1110;shortRx.additional=2220;
            longTx.primary=longRx.additional=300;longTx.additional=301;longRx.primary=302;
            longTx.nominalRange=longRx.nominalRange=20000;
            uint64_t txSeq=0,rxSeq=0,nearSeq=0;
            auto refreshDual=[&]{
                txPos.updated=rxPos.updated=nearPos.updated=now();
                relay.update(70,txPos);relay.update(71,rxPos);relay.update(72,nearPos);
                shortTx.updated=longTx.updated=shortRx.updated=longRx.updated=now();
                relay.updateRadio(70,shortTx);relay.updateRadio(70,longTx,1);relay.updateRadio(71,shortRx);relay.updateRadio(71,longRx,1);
                Header ping;ping.id=70;ping.sequence=++txSeq;send(txSock,endpoint,txKey.seal(ping,Frame{}));
                ping.id=71;ping.sequence=++rxSeq;send(rxSock,endpoint,rxKey.seal(ping,Frame{}));
                ping.id=72;ping.sequence=++nearSeq;send(nearSock,endpoint,nearKey.seal(ping,Frame{}));
            };
            auto sendDual=[&](uint32_t type){refreshDual();Header packet;packet.id=70;packet.type=type;packet.sequence=++txSeq;Frame body=speech;body.audioSequence=txSeq;send(txSock,endpoint,txKey.seal(packet,body));};
            relay.model(0,5000);refreshDual();
            require(waitPacket(txSock,txKey,2,500)&&waitPacket(rxSock,rxKey,2,500)&&waitPacket(nearSock,nearKey,2,500),"Dual-radio handshake failed");
            sendDual(4);sendDual(7);
            bool shortReceived=false,longReceived=false;auto until=now()+500;
            while(now()<until&&!(shortReceived&&longReceived)){
                Bytes data;sockaddr_in from{};Header header;Frame body;
                if(receive(rxSock,data,from)&&rxKey.open(data,header,body)&&header.type==4){
                    shortReceived|=body.radioIndex==0&&body.slot==1&&body.channel==1110;
                    longReceived|=body.radioIndex==1&&body.slot==2&&body.channel==300;
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
            require(shortReceived&&longReceived,"Simultaneous SR/LR monitoring or independent channel identity failed");
            require(!waitPacket(nearSock,nearKey,9,60),"Headset audio leaked to bystander");
            longRx.speaker=true;sendDual(7);
            require(waitPacket(nearSock,nearKey,9,500),"Speaker was not audible to nearby player without radio");
            require(waitPacket(rxSock,rxKey,9,500),"Speaker owner did not receive positional playback");
            require(relay.speakerActivity().find("[71,")!=std::string::npos,"Audible radio speech was not exposed to AI hearing");
            auto monitorSecret=relay.grant(73);
            State monitorState=nearPos;monitorState.updated=now();relay.update(73,monitorState);
            nativeClient.start("127.0.0.1",port,73,monitorSecret,false);nativeClient.update(monitorState);
            auto readyDeadline=now()+1000;while(!nativeClient.connected()&&now()<readyDeadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
            require(nativeClient.connected(),"Speaker monitor handshake failed");
            sendDual(7);auto soundDeadline=now()+500;while(!nativeClient.rx()&&now()<soundDeadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
            require(nativeClient.rx()>0&&nativeClient.sourceList().find(",false,\"71\"]")!=std::string::npos,"Speaker source did not reach client geometry path at the receiver position");
            nativeClient.stop();relay.revoke(73);
            // Drain the nearby listener's packet from that additional monitor probe.
            waitPacket(nearSock,nearKey,9,100);
            nearPos.x=1010;sendDual(7);require(!waitPacket(nearSock,nearKey,9,80),"Speaker exceeded ten-metre cap");
            nearPos.x=1005;nearPos.hearing=false;sendDual(7);require(!waitPacket(nearSock,nearKey,9,80),"Speaker bypassed unconscious hearing restriction");
            nearPos.hearing=true;longRx.additionalCode=1234;sendDual(7);require(!waitPacket(nearSock,nearKey,9,80),"Speaker bypassed receiver code protection");
            longRx.additionalCode=-1;longRx.volume=0;sendDual(7);require(!waitPacket(nearSock,nearKey,9,80),"Muted speaker emitted audio");
            longRx.volume=.7f;longRx.active=false;sendDual(7);require(!waitPacket(nearSock,nearKey,9,80),"Removed long-range radio still broadcast audio");
            closesocket(txSock);closesocket(rxSock);closesocket(nearSock);relay.revoke(70);relay.revoke(71);relay.revoke(72);
            for(int ear=0;ear<3;ear++){
                RadioFilter filter;std::array<float,samples*2> mix{};filter.mix(speech,1,mix,true,ear);
                double leftEnergy=0,rightEnergy=0;for(int i=0;i<samples;i++){leftEnergy+=std::abs(mix[2*i]);rightEnergy+=std::abs(mix[2*i+1]);}
                require((ear==2?leftEnergy==0:leftEnergy>0)&&(ear==1?rightEnergy==0:rightEnergy>0),"Ear routing leaked into unselected ear");
            }
        }
        Key observer(unhex(relay.grant(40)));SOCKET c=socketAt(0);uint64_t observerSeq=0,speakerSeq=2;
        State observerState=two;observerState.x=6;
        auto refresh=[&](){
            two.updated=now();observerState.updated=now();relay.update(20,two);relay.update(40,observerState);
            Header heartbeat;heartbeat.id=20;heartbeat.sequence=++speakerSeq;send(b,endpoint,second.seal(heartbeat,Frame{}));
            heartbeat.id=40;heartbeat.sequence=++observerSeq;send(c,endpoint,observer.seal(heartbeat,Frame{}));
        };
        refresh();require(waitPacket(c,observer,2,1000),"Observer registration failed");
        relay.debug(20,true,two);
        auto start=now(),lastRefresh=now();
        while(now()-start<debugCaptureMs){
            if(now()-lastRefresh>300){refresh();lastRefresh=now();}
            Header recording;recording.id=20;recording.type=3;recording.sequence=++speakerSeq;
            ++speech.audioSequence;send(b,endpoint,second.seal(recording,speech));
            Bytes data;sockaddr_in from{};Header receivedHeader;Frame receivedFrame;
            while(receive(c,data,from)){if(observer.open(data,receivedHeader,receivedFrame))require(receivedHeader.type!=1,"Private diagnostic audio reached another peer");}
            while(receive(b,data,from)){} // Discard keepalive replies during recording.
            std::this_thread::sleep_for(std::chrono::milliseconds(20));
        }
        two.x=8;refresh();bool heardClip=false;deadline=now()+700;
        while(now()<deadline&&!heardClip){
            Bytes data;sockaddr_in from{};Header receivedHeader;Frame receivedFrame;
            if(receive(b,data,from)&&second.open(data,receivedHeader,receivedFrame)&&receivedHeader.type==1){
                require(receivedHeader.id==(20u|0x80000000u),"Missing diagnostic speaker identity");
                require(receivedFrame.x==5 && receivedFrame.range==20,"Diagnostic source moved with listener");
                if(receivedFrame.pcm[0]==2000)heardClip=true;
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(2));
        }
        require(heardClip,"Recorded diagnostic audio did not return through encrypted relay");
        require(!waitPacket(c,observer,1,60),"Private playback reached another peer");
        two.x=30;refresh();std::this_thread::sleep_for(std::chrono::milliseconds(30));
        {Bytes data;sockaddr_in from{};while(receive(b,data,from)){} }
        require(!waitPacket(b,second,1,100),"Diagnostic playback bypassed range cutoff");
        two.x=8;refresh();require(waitPacket(b,second,1,700),"Diagnostic playback did not resume in range");
        relay.debug(20,false,State{});std::this_thread::sleep_for(std::chrono::milliseconds(20));
        {Bytes data;sockaddr_in from{};while(receive(b,data,from)){} }
        require(!waitPacket(b,second,1,100),"Diagnostic playback continued after stop");
        // Radio diagnostics use a frozen transmitter and the listener's live tuning.
        RadioState diagnosticRadio;diagnosticRadio.active=true;diagnosticRadio.primaryCode=42;
        auto refreshDiagnostic=[&](){refresh();diagnosticRadio.updated=now();relay.updateRadio(20,diagnosticRadio);relay.updateRadio(40,diagnosticRadio);};
        refreshDiagnostic();relay.debugRadio(20,1);start=now();lastRefresh=now();
        while(now()-start<debugCaptureMs){
            if(now()-lastRefresh>300){refreshDiagnostic();lastRefresh=now();}
            Header recording;recording.id=20;recording.type=3;recording.sequence=++speakerSeq;
            ++speech.audioSequence;send(b,endpoint,second.seal(recording,speech));
            std::this_thread::sleep_for(std::chrono::milliseconds(20));
        }
        relay.model(1,5000);refreshDiagnostic();
        require(relay.requestedPaths().find("\"2147483668\",\"20\"")!=std::string::npos,"Private radio source omitted from terrain requests");
        relay.path(20u|0x80000000u,20,0);
        require(waitPacket(b,second,4,700),"Private radio playback did not return through terrain policy");
        require(!waitPacket(c,observer,4,80),"Private radio playback leaked to another matching radio");
        auto drainDiagnostic=[&](){std::this_thread::sleep_for(std::chrono::milliseconds(30));Bytes bytes;sockaddr_in from{};while(receive(b,bytes,from)){};};
        diagnosticRadio.primaryCode=43;refreshDiagnostic();drainDiagnostic();
        require(!waitPacket(b,second,4,100),"Diagnostic transmitter followed the listener's changed code");
        diagnosticRadio.primaryCode=42;diagnosticRadio.primary=5000;refreshDiagnostic();drainDiagnostic();
        require(!waitPacket(b,second,4,100),"Diagnostic transmitter followed the listener's changed channel");
        diagnosticRadio.additional=1110;diagnosticRadio.additionalCode=42;refreshDiagnostic();
        require(waitPacket(b,second,4,1200),"Frozen diagnostic channel could not be received on additional slot");
        relay.model(1,5000,"blocked diagnostic");relay.path(20u|0x80000000u,20,10000);refreshDiagnostic();drainDiagnostic();
        require(!waitPacket(b,second,4,100),"Private radio replay bypassed environmental loss");
        relay.model(0,5000);
        diagnosticRadio.active=false;refreshDiagnostic();drainDiagnostic();
        require(!waitPacket(b,second,4,100),"Diagnostic received with no active radio");
        relay.debug(20,false,State{});drainDiagnostic();
        require(!waitPacket(b,second,4,100),"Radio diagnostic continued after stop");
        Client deviceClient;auto deviceSecret=relay.grant(50);
        // Invalid endpoint fails before waveInOpen: test failure recovery without capturing audio.
        deviceClient.start("127.0.0.1",port,50,deviceSecret,true,"missing-test-microphone","default");
        listenerState.updated=now();deviceClient.update(listenerState);relay.update(50,listenerState);
        deadline=now()+1000;while(!deviceClient.connected()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(deviceClient.connected(),"Audio device failure disconnected the voice session");
        require(deviceClient.status().find("Selected microphone is unavailable")!=std::string::npos,"Missing microphone error was not reported");
        deviceClient.selectDevices("another-missing-test-microphone","default");
        std::this_thread::sleep_for(std::chrono::milliseconds(100));
        require(deviceClient.connected(),"Live device selection disconnected the voice session");
        two.updated=now();relay.update(20,two);voice.id=20;voice.type=1;voice.sequence=++speakerSeq;send(b,endpoint,second.seal(voice,speech));
        deadline=now()+500;while(!deviceClient.rx()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(deviceClient.rx()==1,"Voice transport stopped after live device selection");
        deviceClient.stop();
        {
            Key ka(unhex(relay.grant(81))),kb(unhex(relay.grant(82)));
            SOCKET sa=socketAt(0),sb=socketAt(0);Header cabinHeader;cabinHeader.id=81;cabinHeader.sequence=1;
            send(sa,endpoint,ka.seal(cabinHeader,Frame{}));cabinHeader.id=82;send(sb,endpoint,kb.seal(cabinHeader,Frame{}));
            require(waitPacket(sa,ka,2,500)&&waitPacket(sb,kb,2,500),"Cabin registration failed");
            State driver;driver.active=true;driver.range=5;driver.vehicle="test:1";driver.cabin=2;driver.exposed=false;
            State passenger=driver;passenger.x=15;
            auto sync=[&](){driver.updated=passenger.updated=now();relay.update(81,driver);relay.update(82,passenger);};sync();
            cabinHeader.id=81;cabinHeader.sequence=2;cabinHeader.type=1;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(waitPacket(sb,kb,10,500),"Intercom did not bypass proximity range");
            passenger.vehicle="-";passenger.cabin=0;passenger.x=2;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(!waitPacket(sb,kb,1,80),"Enclosed armor leaked outside");
            driver.exposed=true;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(waitPacket(sb,kb,1,500),"Turned-out speech not delivered");
            driver.cabin=3;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(!waitPacket(sb,kb,1,80),"Aircraft speech leaked outside");
            driver.cabin=1;driver.exposed=false;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(waitPacket(sb,kb,1,500),"Ordinary cabin boundary suppressed speech");
            closesocket(sa);closesocket(sb);relay.revoke(81);relay.revoke(82);
        }
        {
            Key txKey(unhex(relay.grant(91))),rxKey(unhex(relay.grant(92)));
            SOCKET txSock=socketAt(0),rxSock=socketAt(0);Header vheader;vheader.id=91;vheader.sequence=1;
            send(txSock,endpoint,txKey.seal(vheader,Frame{}));vheader.id=92;send(rxSock,endpoint,rxKey.seal(vheader,Frame{}));
            require(waitPacket(txSock,txKey,2,500)&&waitPacket(rxSock,rxKey,2,500),"Vehicle speaker registration failed");
            State txState;txState.active=true;txState.x=100;
            State rxState=txState;rxState.x=5;
            State vehicleState=txState;vehicleState.x=0;vehicleState.vehicle="vehicle:test";
            RadioState radio;radio.active=true;radio.nominalRange=20000;radio.primary=300;radio.additional=301;radio.volume=1;radio.speaker=true;
            auto syncVehicle=[&](){txState.updated=rxState.updated=vehicleState.updated=radio.updated=now();relay.update(91,txState);relay.update(92,rxState);relay.updateRadio(91,radio,1);relay.vehicleRadio(1000000,vehicleState,radio);};
            relay.model(0,5000);syncVehicle();vheader.id=91;vheader.type=7;vheader.sequence=2;
            send(txSock,endpoint,txKey.seal(vheader,speech));
            require(waitPacket(rxSock,rxKey,9,500),"Empty vehicle speaker failed for listener without a radio");
            require(relay.speakerActivity().find("1000000")!=std::string::npos,"Vehicle speaker missing AI activity");
            rxState.x=11;syncVehicle();vheader.sequence++;send(txSock,endpoint,txKey.seal(vheader,speech));
            require(!waitPacket(rxSock,rxKey,9,80),"Vehicle speaker exceeded ten metres");
            rxState.x=5;syncVehicle();RadioState off=radio;off.active=false;relay.vehicleRadio(1000000,vehicleState,off);
            vheader.sequence++;send(txSock,endpoint,txKey.seal(vheader,speech));require(!waitPacket(rxSock,rxKey,9,80),"Disabled vehicle speaker kept playing");
            syncVehicle();auto wrongCode=radio;wrongCode.primaryCode=1234;relay.vehicleRadio(1000000,vehicleState,wrongCode);
            vheader.sequence++;send(txSock,endpoint,txKey.seal(vheader,speech));require(!waitPacket(rxSock,rxKey,9,80),"Vehicle speaker ignored code mismatch");
            txState.vehicle=vehicleState.vehicle;txState.x=0;syncVehicle();relay.mounted(91,true,1000000);
            vheader.sequence++;send(txSock,endpoint,txKey.seal(vheader,speech));require(!waitPacket(rxSock,rxKey,9,80),"Vehicle speaker echoed its own mounted transmission");
            closesocket(txSock);closesocket(rxSock);relay.revoke(91);relay.revoke(92);relay.revoke(1000000);
        }
        {
            Key va(unhex(relay.grant(101))),vb(unhex(relay.grant(102)));
            SOCKET asock=socketAt(0),bsock=socketAt(0);Header vh;vh.id=101;vh.sequence=1;send(asock,endpoint,va.seal(vh,Frame{}));vh.id=102;send(bsock,endpoint,vb.seal(vh,Frame{}));
            require(waitPacket(asock,va,2,500)&&waitPacket(bsock,vb,2,500),"Two-vehicle registration failed");
            State astate;astate.active=true;astate.vehicle="101:1";astate.cabin=2;astate.exposed=false;
            State bstate=astate;bstate.vehicle="102:1";bstate.x=100;
            RadioState ar;ar.active=true;ar.nominalRange=20000;ar.primary=300;ar.additional=301;RadioState br=ar;
            State speakerA=astate;speakerA.cabin=0;State speakerB=bstate;speakerB.cabin=0;
            auto syncStations=[&](){astate.updated=bstate.updated=ar.updated=br.updated=speakerA.updated=speakerB.updated=now();relay.update(101,astate);relay.update(102,bstate);relay.updateRadio(101,ar,1);relay.updateRadio(102,br,1);relay.mounted(101,ar.speaker,1000010);relay.mounted(102,br.speaker,1000011);auto sar=ar;sar.active=ar.speaker;auto sbr=br;sbr.active=br.speaker;relay.vehicleRadio(1000010,speakerA,sar);relay.vehicleRadio(1000011,speakerB,sbr);};
            relay.model(1,5000,"vehicle regression");syncStations();
            uint64_t aseq=1,bseq=1;
            auto sendA=[&](){Header hh;hh.id=101;hh.type=7;hh.sequence=++aseq;send(asock,endpoint,va.seal(hh,speech));};
            auto sendB=[&](){Header hh;hh.id=102;hh.type=7;hh.sequence=++bseq;send(bsock,endpoint,vb.seal(hh,speech));};
            relay.path(101,102,0);relay.path(102,101,0);
            sendA();require(waitPacket(bsock,vb,4,500),"Vehicle-to-vehicle headset A to B failed");
            sendB();require(waitPacket(asock,va,4,500),"Vehicle-to-vehicle headset B to A failed");
            br.speaker=true;syncStations();relay.path(101,1000011,0);
            sendA();require(waitPacket(bsock,vb,9,500),"Headset to vehicle speaker failed");
            sendB();require(waitPacket(asock,va,4,500),"Vehicle speaker to headset failed");
            ar.speaker=true;syncStations();relay.path(102,1000010,0);
            sendA();require(waitPacket(bsock,vb,9,500),"Vehicle speaker to speaker failed");
            sendB();require(waitPacket(asock,va,9,500),"Vehicle speaker reverse failed");
            br.primaryCode=4321;syncStations();sendA();require(!waitPacket(bsock,vb,9,80),"Crew station code protection failed");
            br.primaryCode=-1;br.volume=0;syncStations();sendA();require(!waitPacket(bsock,vb,9,80),"Muted crew station played");
            br.volume=1;syncStations();sendA();require(waitPacket(bsock,vb,9,500),"Crew station volume restore failed");
            closesocket(asock);closesocket(bsock);relay.revoke(101);relay.revoke(102);relay.revoke(1000010);relay.revoke(1000011);
        }
        {
            Key ak(unhex(relay.grant(111))),bk(unhex(relay.grant(112)));
            SOCKET aa=socketAt(0),bb=socketAt(0);Header hh;hh.id=111;hh.sequence=1;send(aa,endpoint,ak.seal(hh,Frame{}));hh.id=112;send(bb,endpoint,bk.seal(hh,Frame{}));
            require(waitPacket(aa,ak,2,500)&&waitPacket(bb,bk,2,500),"Tower test registration failed");
            State astate;astate.active=true;State bstate=astate;bstate.x=8500;
            RadioState tx;tx.active=true;tx.nominalRange=5000;RadioState rx=tx;
            State t1=astate,t2=astate,t3=astate;t1.x=4000;t2.x=5500;t3.x=7000;
            uint64_t seqA=1,seqB=1;
            auto syncTowers=[&](){astate.updated=bstate.updated=tx.updated=rx.updated=t1.updated=t2.updated=t3.updated=now();relay.update(111,astate);relay.update(112,bstate);relay.updateRadio(111,tx);relay.updateRadio(112,rx);relay.tower(10000001,t1);relay.tower(10000002,t2);relay.tower(10000003,t3);};
            auto sendTowerA=[&](){Header th;th.id=111;th.type=4;th.sequence=++seqA;send(aa,endpoint,ak.seal(th,speech));};
            auto sendTowerB=[&](){Header th;th.id=112;th.type=4;th.sequence=++seqB;send(bb,endpoint,bk.seal(th,speech));};
            auto pathsTowers=[&](){
                relay.path(111,10000001,0);
                relay.path(10000001,10000002,0);relay.path(10000002,10000001,0);
                relay.path(10000002,10000003,0);relay.path(10000003,10000002,0);
                relay.path(10000003,112,0);relay.path(112,10000003,0);
                relay.path(112,10000002,0);relay.path(112,10000001,0);
            };
            relay.model(1,5000,"tower chain");relay.towerPolicy(true,true,2000);syncTowers();sendTowerA();
            require(!waitPacket(bb,bk,4,80),"Unmeasured tower paths passed audio");
            auto requests=relay.requestedPaths();require(requests.find("10000001")!=std::string::npos&&requests.find("10000003")!=std::string::npos,"Out-of-direct-range links were not requested");
            pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Three-tower forward relay failed");
            require(!waitPacket(bb,bk,4,80),"Cyclic tower route duplicated audio");
            Jammer towerJam;towerJam.x=4750;towerJam.range=500;towerJam.warmup=1;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Clean relay regenerated fully jammed tower hop");
            State alternate=t1;alternate.x=4750;alternate.y=1500;alternate.updated=now();relay.tower(10000004,alternate);
            relay.path(10000001,10000004,0);relay.path(10000004,10000002,0);
            syncTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Unjammed alternate tower route was blocked");
            alternate.active=false;relay.tower(10000004,alternate);
            towerJam.high=999;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Tower route cache ignored jammer frequency band");
            towerJam.high=5120;towerJam.x=8000;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower listener leg bypassed jammer");
            towerJam.x=2000;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"First tower uplink bypassed jammer");
            towerJam.warmup=0;relay.jammer(8,towerJam);
            syncTowers();pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Tower network failed to recover after jammer shutdown");

            sendTowerB();require(!waitPacket(aa,ak,4,80),"Tower chain incorrectly made a one-way link reciprocal");
            rx.primaryCode=4321;syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower relay bypassed receiver code");
            rx.primaryCode=-1;syncTowers();relay.path(10000002,10000003,3000);sendTowerA();require(!waitPacket(bb,bk,4,80),"Terrain-blocked tower hop leaked");
            pathsTowers();t2.active=false;syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Destroyed middle tower still relayed");
            t2.active=true;syncTowers();pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Restored tower chain did not recover");
            relay.towerPolicy(false,true,2000);sendTowerA();require(!waitPacket(bb,bk,4,80),"Server tower disable was ignored");
            relay.towerPolicy(true,true,2000);relay.model(0,5000);syncTowers();pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Independent tower mode failed with direct Arcade");
            relay.model(1,5000,"tower end range");bstate.x=9500;syncTowers();pathsTowers();relay.path(10000003,112,0);sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower-to-player exceeded fixed fade boundary");
            bstate.x=8500;t2.x=6001;syncTowers();pathsTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower-to-tower exceeded two kilometres");
            // Live policy changes must invalidate route quality and scale both hop types.
            relay.towerPolicy(true,true,4000);syncTowers();pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Expanded tower range failed");
            relay.towerPolicy(true,true,1000);syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Half tower range leaked");
            relay.towerPolicy(true,true,0);sendTowerA();require(!waitPacket(bb,bk,4,80),"Zero tower range leaked");
            t2.x=5500;bstate.x=7500;relay.towerPolicy(true,true,2000);syncTowers();pathsTowers();
            auto radioBody=[&](){auto end=now()+500;while(now()<end){Bytes bytes;sockaddr_in from{};Header h;Frame body;if(receive(bb,bytes,from)&&bk.open(bytes,h,body)&&h.type==4)return body;std::this_thread::sleep_for(std::chrono::milliseconds(2));}throw std::runtime_error("Missing tower audio frame");};
            sendTowerA();require(radioBody().pcm==speech.pcm,"Clean towers retained first-hop degradation");
            bstate.x=9000;syncTowers();pathsTowers();sendTowerA();require(radioBody().pcm==speech.pcm,"Tower radius edge is not full strength");
            bstate.x=9250;syncTowers();pathsTowers();sendTowerA();require(radioBody().pcm!=speech.pcm,"Tower fade outside radius missing");
            bstate.x=9500;syncTowers();pathsTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower fade leaked at 500 m boundary");
            bstate.x=7500;relay.towerPolicy(true,true,2000,"tower terrain changed");syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower settings reused stale path penalties");
            pathsTowers();relay.path(10000003,112,2200);sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower listener ignored occlusion");
            relay.towerPolicy(true,true,2000,"tower distance only");syncTowers();pathsTowers();sendTowerA();require(radioBody().pcm==speech.pcm,"Tower occlusion disable failed to restore clear audio");
            relay.towerPolicy(true,false,2000,"tower distance only");syncTowers();sendTowerA();require(radioBody().pcm!=speech.pcm,"Weakest-link toggle failed");
            relay.towerPolicy(true,true,2000);bstate.x=9250;syncTowers();pathsTowers();sendTowerA();require(radioBody().pcm!=speech.pcm,"Clean towers bypassed last-hop degradation");
            relay.path(111,10000001,6000);syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Clean towers regenerated an unreachable first hop");
            relay.towerPolicy(true,true,8000);bstate.x=14900;syncTowers();pathsTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Maximum tower multiplier failed");
            bool badRange=false;try{relay.towerPolicy(true,true,8001);}catch(const std::runtime_error&){badRange=true;}require(badRange,"Excess tower multiplier accepted");
            relay.towerPolicy(true,true,2000);t1.x=4000;t2.x=5999;t2.z=400;t3.x=7998;t3.z=200;bstate.x=9998;bstate.z=0;
            syncTowers();pathsTowers();sendTowerA();require(radioBody().pcm==speech.pcm,"Near-edge elevated tower chain lost clear audio");
            t2.x=6000;syncTowers();
            auto edgeRequests=relay.requestedPaths();require(edgeRequests.find("[\"10000001\",\"10000002\"")!=std::string::npos,"Horizontal tower edge was not scheduled");
            pathsTowers();sendTowerA();require(radioBody().pcm==speech.pcm,"Exact tower radius edge rejected");
            relay.path(10000001,10000002,3000);sendTowerA();require(!waitPacket(bb,bk,4,80),"Horizontal coverage bypassed terrain blocking");
            t2.x=6000.5f;syncTowers();pathsTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Listener fade extended tower-to-tower reach");
            t1.z=t2.z=t3.z=0;
            bstate.x=8500;
            tx.nominalRange=20000;syncTowers();relay.towerPolicy(false,true,2000);relay.path(111,112,0);sendTowerA();require(waitPacket(bb,bk,4,500),"Direct long range failed with towers disabled");
            State gone;relay.tower(10000001,gone);relay.tower(10000002,gone);relay.tower(10000003,gone);relay.revoke(111);relay.revoke(112);closesocket(aa);closesocket(bb);
        }
        {
            Key sk(unhex(relay.grant(121))),rk(unhex(relay.grant(122)));
            SOCKET sender=socketAt(0),receiver=socketAt(0);Header boosterHello;boosterHello.id=121;boosterHello.sequence=1;send(sender,endpoint,sk.seal(boosterHello,Frame{}));boosterHello.id=122;send(receiver,endpoint,rk.seal(boosterHello,Frame{}));
            require(waitPacket(sender,sk,2,500)&&waitPacket(receiver,rk,2,500),"Booster range test handshake failed");
            State from;from.active=true;State to=from;
            RadioState tx;tx.active=true;RadioState rx=tx;uint64_t sequence=1;
            relay.towerPolicy(false,true,2000);relay.model(0,5000,"booster range tests");
            auto checkRange=[&](float range,float metres,bool expected){
                tx.nominalRange=range;to.x=metres;from.updated=to.updated=tx.updated=rx.updated=now();
                relay.update(121,from);relay.update(122,to);relay.updateRadio(121,tx);relay.updateRadio(122,rx);
                Header frame;frame.id=121;frame.type=4;frame.sequence=++sequence;send(sender,endpoint,sk.seal(frame,speech));
                require(waitPacket(receiver,rk,4,expected?500:80)==expected,"Boosted transmit range routing failed");
            };
            checkRange(5000,7500,false);checkRange(10000,7500,true);checkRange(5000,7500,false);
            checkRange(20000,30000,false);checkRange(40000,30000,true);checkRange(20000,30000,false);
            relay.model(0,20000,"booster with range coefficient");checkRange(40000,120000,true);
            checkRange(100000,300000,true);
            relay.revoke(121);relay.revoke(122);closesocket(sender);closesocket(receiver);
        }
        closesocket(c);
        closesocket(a);closesocket(b);relay.stop();
        std::cout<<"PASS: jammer geometry, warmup, band presets, angle tolerance, authenticated direct blocking and tower uplink/hop/downlink blocking; directed multi-hop tower relay, one-way reach, cycle deduplication, terrain loss, destroyed towers, tower hop limits, full-strength radius, fixed listener fade, occlusion cache refresh, code matching, server toggle, independent modes, clean regeneration and live zero/half/double/quadruple range; unoccupied vehicle speaker reception, ten-metre cap, code matching, shutdown, AI activity, no mounted self-echo; vehicle cabin policy, authenticated intercom routing, turned-out exception, aircraft isolation, intercom DSP; obstruction frequency filtering, reduced ranges, clear-path fidelity, smooth transitions, geometry handoff and cleanup; waveform-preserving batched capture, jittered replay clock, crypto authentication, stereo direction, range, UDP relay, replay rejection, inactive listener, revocation, native client handshake/receive/stop, private diagnostic capture and encrypted playback, fixed source, diagnostic range and stop, live device selection and failure without reconnect. No microphone opened.\n";
        return 0;
    }catch(const std::exception& ex){std::cerr<<"FAIL: "<<ex.what()<<'\n';return 1;}
}
