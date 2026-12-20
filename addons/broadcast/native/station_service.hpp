// Station source selection and listening policy only. MusicClient owns sending.
class StationService {
    Relay& voice;Relay& music;std::mutex mutex;
    std::unique_ptr<MusicSource> catalog;
    struct Station {std::shared_ptr<MusicClient> sender;bool enabled=false,playing=false;uint64_t updated=0,token=0;std::deque<Frame> speech;};
    std::map<uint32_t,Station> stations;
    uint64_t generation=0,ticks=0,lateResets=0,peakLateMs=0,emitted=0,emptyPlaying=0,workerErrors=0;
    bool produce(uint32_t id,uint64_t token,MusicSource& source,Frame& frame,uint64_t time,uint64_t elapsed){
        std::lock_guard lock(mutex);
        auto it=stations.find(id);if(it==stations.end()||it->second.token!=token)return false;
        ++ticks;peakLateMs=std::max(peakLateMs,elapsed-20);if(elapsed>100)++lateResets;
        auto speech=voice.takeStationSpeech();
        for(auto& [station,f]:speech){auto target=stations.find(station);if(target!=stations.end()&&target->second.enabled&&time-target->second.updated<1500){auto& q=target->second.speech;if(q.size()>=10)q.pop_front();q.push_back(f);}}
        auto& s=it->second;
        if(!s.enabled||time-s.updated>1500){source.gate(false);s.speech.clear();return false;}
        bool hasMusic=source.take(frame);if(s.playing&&!hasMusic)++emptyPlaying;
        bool speaking=!s.speech.empty();
        if(speaking){MusicPcm pcm{};if(hasMusic)pcm=musicDecode(frame);auto f=s.speech.front();s.speech.pop_front();for(int i=0;i<musicSamples;i++){
            float at=float(i)*samples/musicSamples;int a=int(at),b=std::min(a+1,samples-1);float v=f.pcm[a]+(f.pcm[b]-f.pcm[a])*(at-a);
            pcm[i]=int16_t(std::clamp(pcm[i]*.25f+v,-32767.f,32767.f));
        }musicEncode(pcm,frame);}
        return hasMusic||speaking;
    }
public:
    StationService(Relay& v,Relay& m):voice(v),music(m){}
    ~StationService(){reset();}
    void reset(){
        // Join outside the registry lock: a sender may be finishing a source callback.
        std::map<uint32_t,Station> removed;
        {std::lock_guard lock(mutex);removed.swap(stations);}
        for(auto& [id,s]:removed)s.sender->stop();
        std::lock_guard lock(mutex);ticks=lateResets=peakLateMs=emitted=emptyPlaying=workerErrors=0;
    }
    std::string command(const std::string& action,std::istringstream& in){
        std::unique_lock lock(mutex);
        if(action=="diagnostics")return "["+std::to_string(ticks)+","+std::to_string(lateResets)+","+std::to_string(peakLateMs)+","+std::to_string(emitted)+","+std::to_string(emptyPlaying)+","+std::to_string(workerErrors)+"]";
        if(!catalog)catalog=std::make_unique<MusicSource>();
        if(action=="folder"){std::string path;std::getline(in>>std::ws,path);catalog->setFolder(path);return "OK";}
        if(action=="refresh"){catalog->rescan();return "OK";}
        if(action=="list"||action=="indices"){int offset=0;if(!(in>>offset)||offset<0)throw std::runtime_error("Invalid catalog page");return catalog->list(-1,action=="indices",offset);}
        if(action=="count")return catalog->count(-1);
        if(action=="catalogStatus")return catalog->status();
        uint32_t id=0;if(!(in>>id)||!id||id>8)throw std::runtime_error("Station limit is eight");
        if(action=="remove"){
            auto found=stations.find(id);if(found==stations.end())return "OK";
            auto sender=found->second.sender;stations.erase(found);lock.unlock();sender->stop();return "OK";
        }
        if(!stations.count(id)){
            auto& added=stations[id];added.token=++generation;added.sender=std::make_shared<MusicClient>();auto token=added.token;
            added.sender->startServerSource(
                [this,id,token](MusicSource& source,Frame& frame,uint64_t time,uint64_t elapsed){
                    try{return produce(id,token,source,frame,time,elapsed);}catch(...){std::lock_guard guard(mutex);++workerErrors;return false;}
                },
                [this,id,token](const Frame& frame){
                    std::lock_guard guard(mutex);auto it=stations.find(id);
                    if(it==stations.end()||it->second.token!=token||!it->second.enabled)return;
                    try{music.stationFrame(id,frame);++emitted;}catch(...){++workerErrors;}
                });
        }
        auto& s=stations[id];auto& source=s.sender->serverSource();
        if(action=="select"){int index;uint64_t epoch;if(!(in>>index>>epoch))throw std::runtime_error("Invalid server track");source.selectFile(id,catalog->fileAt(index),epoch);return "OK";}
        if(action=="gate"){int enabled,playing;if(!(in>>enabled>>playing)||enabled<0||enabled>1||playing<0||playing>1)throw std::runtime_error("Invalid broadcast gate");s.enabled=enabled!=0;s.updated=now();s.playing=playing!=0;source.gate(s.enabled&&s.playing);return "OK";}
        if(action=="status")return "["+source.status()+","+source.timing()+"]";
        throw std::runtime_error("Unknown broadcast operation");
    }
};
