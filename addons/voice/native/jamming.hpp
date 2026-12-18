// Original gameplay interference model, not a measured RF link budget.
// All geometry and policy inputs are supplied by the game server.
struct Jammer {
    float x=0,y=0,z=0,range=5000,bearing=0,warmup=0;
    int low=300,high=5120;
    bool directional=false;
    uint64_t updated=0;
};
static float jammerPressure(const Jammer& j,float x,float y,float z,int channel,bool realism,float shielding=0){
    if(channel<j.low||channel>j.high||j.warmup<=0)return 0;
    float dx=x-j.x,dy=y-j.y,dz=z-j.z;
    float horizontal=std::hypot(dx,dy),metres=realism?std::hypot(horizontal,dz):horizontal;
    if(metres>=j.range)return 0;
    float beam=1;
    if(j.directional&&horizontal>.01f){
        float radians=j.bearing*3.14159265359f/180.f;
        float along=dx*std::sin(radians)+dy*std::cos(radians);
        if(along<=0)return 0;
        float across=std::abs(dx*std::cos(radians)-dy*std::sin(radians));
        float width=along*1000.f/j.range;
        beam=std::clamp((width-across)/std::max(.01f,width*.2f),0.f,1.f);
    }
    float distance=metres+std::max(0.f,shielding);
    float edge=std::clamp(1.f-distance/j.range,0.f,1.f);
    // Realism sums calibrated interference power; Arcade has a strong inner half and soft edge.
    return j.warmup*beam*(realism?4.f*edge*edge:std::clamp(2.f*edge,0.f,1.f));
}
static float jammedQuality(float signal,float pressure,bool realism){
    return realism?std::max(0.f,signal-.5f*pressure):signal*(1.f-std::clamp(pressure,0.f,1.f));
}
struct JammingEnvelope {
    float value=0;uint64_t updated=0;bool initialized=false;
    float sample(float target,uint64_t time){
        if(!initialized||time-updated>5000){value=target;initialized=true;}
        else {float mix=1.f-std::exp(-float(time-updated)/350.f);value+=(target-value)*mix;}
        updated=time;return value;
    }
};
struct JammingPath {
    std::array<float,3> from{},to{};float low=0,high=0;uint64_t updated=0;
    float at(int channel)const{
        float blend=std::clamp(std::log(float(channel)/300.f)/std::log(5120.f/300.f),0.f,1.f);
        return low+(high-low)*blend;
    }
};
