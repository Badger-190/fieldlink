// Dedicated music transport and render worker. No voice state, buffers, socket or device ownership.
static float musicListeningGain(float master,float emitter){return master*master*emitter*emitter;}
// The existing regular-music deadline rule, shared by both source origins.
static bool musicFrameDue(uint64_t time,uint64_t& clock){
    if(time-clock<20)return false;
    clock=time-clock>100?time:clock+20;
    return true;
}
class MusicClient {
    MusicSource source;
    using ServerProducer=std::function<bool(MusicSource&,Frame&,uint64_t,uint64_t)>;
    using ServerSink=std::function<void(const Frame&)>;
    ServerProducer serverProducer;ServerSink serverSink;
    struct Pending {Frame frame;uint64_t time;};
    struct Spatial {Frame frame;uint64_t updated=0,checked=0;std::array<float,3> path{0,0,1};bool outdoor=false;std::array<float,3> arrival{};bool routed=false;};
    std::mutex mutex;State listener;ZeusListening listening;std::map<uint32_t,RouteHint> routeHints;std::string output="default",error;uint64_t deviceRevision=0;
    std::map<uint32_t,Spatial> positions;
    float listeningMaster=1;std::map<uint32_t,float> listeningVolumes;
    std::atomic<bool> running{false},ready{false};std::thread worker;
    std::atomic<uint64_t> ack{0},sent{0},received{0},mixed{0},starved{0},deviceUnderruns{0};
    SOCKET socket=INVALID_SOCKET;sockaddr_in server{};std::shared_ptr<Key> key;uint32_t id=0;
public:
    ~MusicClient(){stop();}
    // Server-only source: reuse this sender worker without a client socket or output device.
    void startServerSource(ServerProducer producer,ServerSink sink){
        stop();serverProducer=std::move(producer);serverSink=std::move(sink);sent=0;
        running=true;worker=std::thread([this]{loop(false);});
    }
    MusicSource& serverSource(){return source;}
    void start(const std::string& host,uint16_t port,uint32_t peer,const std::string& secret,bool audio=true,const std::string& ="",const std::string& device="default"){
        stop();server={};server.sin_family=AF_INET;server.sin_port=htons(port);
        server.sin_addr=resolveServerAddress(host);
        key=std::make_shared<Key>(unhex(secret));id=peer;socket=socketAt(0);ack=0;sent=0;received=0;mixed=0;starved=0;deviceUnderruns=0;
        {std::lock_guard lock(mutex);output=device;++deviceRevision;error.clear();listener=State{};listening=ZeusListening{};positions.clear();listeningVolumes.clear();}
        running=true;worker=std::thread([this,audio]{loop(audio);});
    }
    void stop(){running=false;if(worker.joinable())worker.join();source.stop();serverProducer={};serverSink={};ready=false;ack=0;if(socket!=INVALID_SOCKET)closesocket(socket);socket=INVALID_SOCKET;std::lock_guard lock(mutex);positions.clear();}
    bool connected()const{return running&&ack&&now()-ack<2000;}
    void zeus(const ZeusListening& z){std::lock_guard lock(mutex);if(listening.mode!=z.mode||listening.secondary.vehicle!=z.secondary.vehicle||monitorToken(listening)!=monitorToken(z)){positions.clear();routeHints.clear();}listening=z;}
    void routeHint(uint32_t emitter,const RouteHint& hint){std::lock_guard lock(mutex);if(routeHints.size()<64||routeHints.count(emitter)){auto lastHintSent=routeHints[emitter].sent;routeHints[emitter]=hint;routeHints[emitter].sent=lastHintSent;}}
    void update(const State& s){std::lock_guard lock(mutex);listener=s;}
    void selectDevices(const std::string&,const std::string& device){std::lock_guard lock(mutex);if(output!=device){output=device;++deviceRevision;}}
    std::string status(){std::lock_guard lock(mutex);return "["+std::string(connected()?"true":"false")+","+quoteSqf(error)+"]";}
    void occlusion(uint32_t peer,float strength,float muffle=-1,float volume=-1,bool outdoor=false,const std::array<float,3>* arrival=nullptr){
        if(arrival)for(float value:*arrival)if(!std::isfinite(value)||std::abs(value)>1e7f)throw std::runtime_error("Invalid music arrival");
        if(muffle<0)muffle=strength;if(volume<0)volume=std::pow(.8f,strength);
        if(!std::isfinite(strength)||strength<0||strength>3||!std::isfinite(muffle)||muffle<0||muffle>3||!std::isfinite(volume)||volume<0||volume>1)throw std::runtime_error("Invalid music acoustic path");
        std::lock_guard lock(mutex);auto it=positions.find(peer);if(it!=positions.end()){it->second.path={strength,muffle,volume};it->second.outdoor=outdoor;it->second.routed=arrival!=nullptr;if(arrival)it->second.arrival=*arrival;it->second.checked=now();}
    }
    std::string sourceList(){std::lock_guard lock(mutex);std::ostringstream out;out<<'[';bool comma=false;for(auto it=positions.begin();it!=positions.end();){if(now()-it->second.updated>1500){it=positions.erase(it);continue;}auto& f=it->second.frame;if(comma)out<<',';comma=true;out<<"[\""<<it->first<<"\","<<f.x<<','<<f.y<<','<<f.z<<",false,\""<<f.emitter<<"\","<<f.slot<<"]";++it;}return out.str()+"]";}
    std::string musicCommand(const std::string& action,std::istringstream& in){
        if(action=="volume"){uint32_t emitter;float level;if(!(in>>emitter>>level)||emitter>4096||!std::isfinite(level)||level<0||level>1)throw std::runtime_error("Invalid personal music volume");std::lock_guard lock(mutex);if(emitter==0)listeningMaster=level;else listeningVolumes[emitter]=level;return "OK";}
        if(action=="folder"){std::string path;std::getline(in>>std::ws,path);source.setFolder(path);return "OK";}
        if(action=="timing")return source.timing();
        if(action=="seek"){double seconds;if(!(in>>seconds))throw std::runtime_error("Invalid seek");source.seek(seconds);return "OK";}
        if(action=="retarget"){uint32_t from,to;if(!(in>>from>>to))throw std::runtime_error("Invalid handoff");source.retarget(from,to);return "OK";}
        if(action=="delete"){std::string name;std::getline(in>>std::ws,name);source.deletePlaylist(name);return "OK";}
        if(action=="addCurrent"){uint32_t emitter;std::string name;if(!(in>>emitter))throw std::runtime_error("Invalid music source");std::getline(in>>std::ws,name);source.addCurrent(emitter,name);return "OK";}
        if(action=="create"){std::string name;std::getline(in>>std::ws,name);source.createPlaylist(name);return "OK";}
        if(action=="add"){int index;std::string name;if(!(in>>index))throw std::runtime_error("Invalid song");std::getline(in>>std::ws,name);source.addToPlaylist(index,name);return "OK";}
        if(action=="rescan"){source.rescan();return "OK";}
        if(action=="count"){int playlist=-1;in>>playlist;return source.count(playlist);}
        if(action=="playlists")return source.playlistList();
        if(action=="list"||action=="indices"){int playlist=0,offset=0;in>>playlist>>offset;return source.list(playlist,action=="indices",offset);}
        if(action=="status")return source.status();
        if(action=="diagnostics"){std::lock_guard lock(mutex);return "["+std::string(ready?"true":"false")+","+std::to_string(sent)+","+std::to_string(received)+","+std::to_string(mixed)+","+quoteSqf(error)+","+std::to_string(starved)+","+std::to_string(deviceUnderruns)+"]";}
        if(action=="stop"){source.stop();return "OK";}
        if(action=="select"){uint32_t speaker;int track;uint64_t epoch;if(!(in>>speaker>>track>>epoch))throw std::runtime_error("Invalid music selection");source.select(speaker,track,epoch);return "OK";}
        if(action=="gate"){int enabled;if(!(in>>enabled)||(enabled!=0&&enabled!=1))throw std::runtime_error("Invalid music gate");source.gate(enabled!=0);return "OK";}
        throw std::runtime_error("Unknown music command");
    }
private:
    void sendSource(uint64_t time,uint64_t& clock,uint64_t& audioSequence,uint64_t& outgoing){
        auto previous=clock;
        if(!musicFrameDue(time,clock))return;
        Frame f;
        if(serverProducer){
            if(serverProducer(source,f,time,previous?time-previous:20)){f.audioSequence=++audioSequence;serverSink(f);++sent;}
        }else if(connected()&&source.take(f)){
            f.audioSequence=++audioSequence;Header h;h.id=id;h.type=11;h.sequence=++outgoing;send(socket,server,key->seal(h,f));++sent;
        }
    }
    void loop(bool audio)noexcept{
        try{
            ComScope com;Playback playback;uint64_t applied=UINT64_MAX,retry=0,heartbeat=0,hintClock=0,clock=0,outgoing=0,audioSequence=0;
            std::map<uint32_t,uint64_t> lastSequence;
            std::map<uint32_t,std::deque<Pending>> queues;std::map<uint32_t,MusicFilter> filters;std::map<uint32_t,bool> primed;
            int previousMode=0;uint32_t previousMonitor=0;
            while(running){
                if(serverProducer){sendSource(now(),clock,audioSequence,outgoing);std::this_thread::sleep_for(std::chrono::milliseconds(2));continue;}
                State current;ZeusListening listeningNow;std::string device;uint64_t revision;std::map<uint32_t,Spatial> spatial;float master;std::map<uint32_t,float> volumes;
                {std::lock_guard lock(mutex);current=listener;listeningNow=listening;device=output;revision=deviceRevision;spatial=positions;master=listeningMaster;volumes=listeningVolumes;}
                auto time=now();if(time-current.updated>1000)current.active=false;
                int mode=listeningNow.active(time)?listeningNow.mode:0;auto monitor=monitorToken(listeningNow);
                if(mode!=previousMode||monitor!=previousMonitor){queues.clear();filters.clear();primed.clear();previousMode=mode;previousMonitor=monitor;}
                if(audio&&(revision!=applied||(!ready&&time>=retry))){
                    playback.close();ready=false;applied=revision;retry=time+5000;
                    try{playback.open(device,musicRate);ready=true;std::lock_guard lock(mutex);error.clear();}
                    catch(const std::exception& ex){playback.close();std::lock_guard lock(mutex);error=ex.what();}
                }
                if(time-heartbeat>=500){Header h;h.id=id;h.sequence=++outgoing;send(socket,server,key->seal(h,Frame{}));heartbeat=time;}
                if(listeningNow.active(time)&&listeningNow.hasSecondary&&time-hintClock>=250){
                    hintClock=time;std::lock_guard lock(mutex);int count=0;
                    for(auto it=routeHints.begin();it!=routeHints.end();){auto& hint=it->second;if(time-hint.updated>2000){it=routeHints.erase(it);continue;}
                        if(count<16&&time-hint.sent>=500){Frame data;data.emitter=it->first;data.x=hint.strength[0];data.y=hint.volume[0];data.z=hint.strength[1];data.range=hint.volume[1];data.slot=hint.preferred;Header h;h.id=id;h.type=13;h.sequence=++outgoing;send(socket,server,key->seal(h,data));hint.sent=time;++count;}++it;
                    }
                }
                for(int n=0;n<64;n++){
                    Bytes wire;sockaddr_in from{};if(!receive(socket,wire,from))break;
                    if(from.sin_addr.s_addr!=server.sin_addr.s_addr||from.sin_port!=server.sin_port)continue;
                    Header h;Frame f;if(!key->open(wire,h,f)||h.sequence<=lastSequence[h.id])continue;
                    lastSequence[h.id]=h.sequence;if(h.type==2){ack=time;continue;}
                    if(h.type!=11||!(h.id&0x01000000u))continue;
                    if(!std::isfinite(f.x)||!std::isfinite(f.y)||!std::isfinite(f.z)||!std::isfinite(f.range)||f.range<=0||f.range>200||f.code<0||f.code>4||f.channel<0||f.channel>100)continue;
                    ++received;
                    {std::lock_guard lock(mutex);if(!positions.count(h.id)&&positions.size()>=8)continue;auto& pos=positions[h.id];if(pos.frame.slot!=f.slot)pos.checked=0;pos.frame=f;pos.updated=time;}
                    if((current.active&&current.hearing)||listeningNow.active(time)){auto& q=queues[h.id];if(q.size()>=12)q.pop_front();q.push_back({f,time});}
                }
                sendSource(time,clock,audioSequence,outgoing);
                try{
                    for(int fill=0;ready&&playback.queued()<playback.targetBlocks()&&fill<6;fill++){
                        std::array<float,musicSamples*2> mix{};
                        for(auto it=queues.begin();it!=queues.end();){
                            auto peer=it->first;auto& q=it->second;
                            while(!q.empty()&&time-q.front().time>240)q.pop_front();
                            auto pos=spatial.find(peer);bool valid=pos!=spatial.end()&&pos->second.checked&&time-pos->second.checked<1000;
                            if(((!current.active||!current.hearing)&&!listeningNow.active(time))||(q.empty()&&!valid)){filters.erase(peer);primed.erase(peer);it=queues.erase(it);continue;}
                            if(q.empty()){if(primed[peer]){primed[peer]=false;++starved;}++it;continue;}
                            if(!primed[peer]){if(q.size()<6&&time-q.front().time<120){++it;continue;}primed[peer]=true;}
                            if(valid||q.front().frame.clearCabin){auto path=q.front().frame.clearCabin?std::array<float,3>{0,0,1}:pos->second.path;std::array<float,musicSamples*2> emitterMix{};filters[peer].mix(listeningNow.at(q.front().frame.slot,current,time),q.front().frame,path,emitterMix,valid&&pos->second.outdoor,valid&&pos->second.routed?&pos->second.arrival:nullptr);auto volume=volumes.find(q.front().frame.emitter);float personal=musicListeningGain(master,volume==volumes.end()?1.f:volume->second);
                            for(size_t n=0;n<mix.size();n++){mix[n]+=emitterMix[n]*personal;}q.pop_front();++mixed;}++it;
                        }
                        std::array<int16_t,musicSamples*2> pcm{};for(size_t i=0;i<pcm.size();i++)pcm[i]=int16_t(std::clamp(mix[i],-32767.f,32767.f));playback.append(pcm);
                    }
                    if(ready){playback.pump();deviceUnderruns=playback.underrunCount();}
                }catch(const std::exception& ex){playback.close();ready=false;retry=now()+5000;std::lock_guard lock(mutex);error=ex.what();}
                std::this_thread::sleep_for(std::chrono::milliseconds(2));
            }
        }catch(const std::exception& ex){std::lock_guard lock(mutex);error=ex.what();running=false;}
        ready=false;
    }
};
