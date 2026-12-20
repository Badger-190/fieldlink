// Mission recordings use bounded mono PCM, transferred through authenticated SQF requests.
// No disk writes and no automatic microphone activation.
class IntelAudio {
    std::mutex mutex;
    std::vector<unsigned char> recording, incoming;
    size_t cursor=0;
    bool recordingActive=false, playing=false;
    RadioFilter filter;
    static int digit(char c){if(c>='0'&&c<='9')return c-'0';if(c>='a'&&c<='f')return c-'a'+10;return -1;}
public:
    static constexpr size_t limit=sampleRate*30, chunk=4000;
    void reset(){std::lock_guard lock(mutex);recording.clear();incoming.clear();recordingActive=false;playing=false;cursor=0;filter=RadioFilter{};}
    void begin(){std::lock_guard lock(mutex);recording.clear();recordingActive=true;playing=false;}
    bool capture(const std::array<int16_t,samples>& pcm){
        std::lock_guard lock(mutex);if(!recordingActive)return false;
        for(auto v:pcm){if(recording.size()==limit){recordingActive=false;break;}recording.push_back(static_cast<unsigned char>((int(v)+32768)/256));}
        return true;
    }
    size_t finish(){std::lock_guard lock(mutex);recordingActive=false;return (recording.size()+chunk-1)/chunk;}
    std::string read(size_t index){
        std::lock_guard lock(mutex);if(index>=120)throw std::runtime_error("Recording chunk out of range");
        size_t start=index*chunk;if(start>=recording.size())return "";
        const char* hex="0123456789abcdef";std::string result;
        for(size_t i=start;i<std::min(start+chunk,recording.size());i++){auto v=recording[i];result+=hex[v>>4];result+=hex[v&15];}return result;
    }
    void load(size_t index,const std::string& hex){
        if(hex.empty()||hex.size()>chunk*2||hex.size()%2||index>=120)throw std::runtime_error("Invalid recording chunk");
        std::vector<unsigned char> bytes;for(size_t i=0;i<hex.size();i+=2){int a=digit(hex[i]),b=digit(hex[i+1]);if(a<0||b<0)throw std::runtime_error("Invalid recording encoding");bytes.push_back(static_cast<unsigned char>(a*16+b));}
        std::lock_guard lock(mutex);if(index==0){incoming.clear();playing=false;cursor=0;filter=RadioFilter{};}
        if(incoming.size()!=index*chunk||incoming.size()+bytes.size()>limit)throw std::runtime_error("Recording sequence mismatch");
        incoming.insert(incoming.end(),bytes.begin(),bytes.end());
    }
    void play(){std::lock_guard lock(mutex);cursor=0;filter=RadioFilter{};playing=!incoming.empty();}
    void stop(){std::lock_guard lock(mutex);playing=false;}
    void mix(std::array<float,samples*2>& sum){
        std::lock_guard lock(mutex);if(!playing)return;Frame frame;
        for(int i=0;i<samples;i++){if(cursor>=incoming.size()){playing=false;break;}frame.pcm[i]=static_cast<int16_t>(int(incoming[cursor++])*256-32768);}
        filter.mix(frame,.8f,sum,true);
    }
};
