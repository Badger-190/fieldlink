// Receive-only scanning. Active PRI/ADD receivers are never retuned by this state.
struct ScanChannel {
    int frequency=0,code=-1,band=0;
    bool operator==(const ScanChannel&)const=default;
};
struct RadioScanner {
    std::vector<ScanChannel> channels;
    uint64_t updated=0,heldUntil=0,activeUntil=0;
    int heldFrequency=0,heldCode=-1;
    void configure(const std::vector<ScanChannel>& value,uint64_t time){
        if(channels!=value){heldUntil=0;heldFrequency=0;}
        channels=value;updated=time;
    }
    bool contains(int frequency,int code,const RadioState& sr,const RadioState& lr,uint64_t time)const{
        if(time-updated>1500)return false;
        for(const auto& c:channels){const auto& rx=c.band?lr:sr;
            if(rx.active&&time-rx.updated<=1500&&c.frequency==frequency&&c.code==code)return true;
        }
        return false;
    }
    void active(uint64_t time){activeUntil=time+700;heldUntil=0;heldFrequency=0;}
    bool receive(int frequency,int code,const RadioState& sr,const RadioState& lr,uint64_t time){
        if(time<activeUntil||!contains(frequency,code,sr,lr,time))return false;
        if(time<heldUntil&&(frequency!=heldFrequency||code!=heldCode))return false;
        heldFrequency=frequency;heldCode=code;heldUntil=time+700;return true;
    }
};
