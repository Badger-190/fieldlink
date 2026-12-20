// Original Fieldlink mono 48 kHz IMA ADPCM transport. Every block is independently decodable.
constexpr int musicRate=48000, musicSamples=960;
using MusicPcm=std::array<int16_t,musicSamples>;
constexpr int musicSteps[]={7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767};
constexpr int musicIndices[]={-1,-1,-1,-1,2,4,6,8};
static int musicNibble(int code,int& predictor,int& index){
    int step=musicSteps[index],delta=step/8;
    if(code&1)delta+=step/4;if(code&2)delta+=step/2;if(code&4)delta+=step;
    predictor=std::clamp(predictor+((code&8)?-delta:delta),-32768,32767);
    index=std::clamp(index+musicIndices[code&7],0,88);return predictor;
}
static void musicEncode(const MusicPcm& pcm,Frame& frame){
    auto* bytes=reinterpret_cast<unsigned char*>(frame.pcm.data());
    frame.pcm.fill(0);int predictor=pcm[0],index=40;
    bytes[0]=static_cast<unsigned char>(predictor&255);bytes[1]=static_cast<unsigned char>((predictor>>8)&255);bytes[2]=static_cast<unsigned char>(index);
    for(int i=1;i<musicSamples;i++){
        int diff=int(pcm[i])-predictor,code=diff<0?8:0;diff=std::abs(diff);int step=musicSteps[index];
        if(diff>=step){code|=4;diff-=step;}if(diff>=step/2){code|=2;diff-=step/2;}if(diff>=step/4)code|=1;
        musicNibble(code,predictor,index);bytes[4+(i-1)/2]|=static_cast<unsigned char>(code<<(((i-1)%2)*4));
    }
}
static MusicPcm musicDecode(const Frame& frame){
    const auto* bytes=reinterpret_cast<const unsigned char*>(frame.pcm.data());MusicPcm pcm{};
    int predictor=int16_t(unsigned(bytes[0])|(unsigned(bytes[1])<<8)),index=std::min(88,int(bytes[2]));pcm[0]=int16_t(predictor);
    for(int i=1;i<musicSamples;i++)pcm[i]=int16_t(musicNibble((bytes[4+(i-1)/2]>>(((i-1)%2)*4))&15,predictor,index));
    return pcm;
}
static float musicDeliveryRange(float nominal){return nominal*1.25f;}
static float outdoorMusicGain(float distanceMetres,float nominal,float obstruction){
    if(nominal<=0)return 0;
    float ratio=std::clamp(distanceMetres/musicDeliveryRange(nominal),0.f,1.f);
    float fade=1-ratio*ratio;
    return fade*fade*std::exp(-std::max(0.f,obstruction)*.35f);
}
struct MusicFilter {
    float bass=0,mid=0,muffle=0,cabinMuffle=0,left=0,right=0,pan=0,headingX=0,headingY=1;
    std::array<float,3> easedPath{0,0,1};float easedCabin=0;bool pathReady=false;float outdoorAmount=0;std::array<float,3> arrival{};bool arrivalReady=false;
    void mix(const State& listener,const Frame& incoming,const std::array<float,3>& targetPath,std::array<float,musicSamples*2>& sum,bool outdoor=false,const std::array<float,3>* routed=nullptr){
        if(targetPath[0]<0)return;
        if(!pathReady){easedPath=targetPath;easedCabin=incoming.cabinLoss;pathReady=true;}
        for(size_t n=0;n<3;n++)easedPath[n]+=(targetPath[n]-easedPath[n])*.08f;
        easedCabin+=(incoming.cabinLoss-easedCabin)*.08f;
        const auto& path=easedPath;Frame frame=incoming;frame.cabinLoss=easedCabin;
        auto pcm=musicDecode(frame);
        State view=listener;Frame position=frame;
        // Cabin playback follows the local listener, never a delayed server position.
        if(frame.clearCabin){position.x=listener.x;position.y=listener.y;position.z=listener.z;pan=0;}
        float heading=std::hypot(listener.dx,listener.dy);
        if(heading>.1f){headingX=listener.dx/heading;headingY=listener.dy/heading;}
        view.dx=headingX;view.dy=headingY;
        // Smooth path direction independently of source transport; never change cabin positioning.
        std::array<float,3> target{position.x,position.y,position.z};
        if(outdoor&&routed&&incoming.cabinLoss==0&&!incoming.clearCabin)target=*routed;
        if(!arrivalReady){arrival=target;arrivalReady=true;}
        for(size_t i=0;i<3;i++)arrival[i]+=(target[i]-arrival[i])*.025f;
        if(outdoor&&routed&&incoming.cabinLoss==0&&!incoming.clearCabin){
            // Interpolated corners cannot shorten the propagation path below either straight distance.
            float dx=arrival[0]-listener.x,dy=arrival[1]-listener.y,dz=arrival[2]-listener.z;
            float radius=std::sqrt(dx*dx+dy*dy+dz*dz);
            float tx=target[0]-listener.x,ty=target[1]-listener.y,tz=target[2]-listener.z;
            float length=std::max(distance(listener,incoming),std::sqrt(tx*tx+ty*ty+tz*tz));
            if(radius>.01f){position.x=listener.x+dx/radius*length;position.y=listener.y+dy/radius*length;position.z=listener.z+dz/radius*length;}
        }
        position.range=musicDeliveryRange(frame.range);
        outdoorAmount+=((outdoor&&incoming.cabinLoss==0&&!incoming.clearCabin?1.f:0.f)-outdoorAmount)*.04f;
        auto [l,r]=gains(view,position);
        float amplitude=std::hypot(l,r);
        float desired=amplitude>0?(r*r-l*l)/(amplitude*amplitude):0;
        // A tiny displacement through the listener must not flip full left to full right.
        float horizontal=std::hypot(position.x-listener.x,position.y-listener.y);
        desired*=std::clamp(horizontal/2.f,0.f,1.f);
        pan+=(desired-pan)*.15f;
        l=amplitude*std::sqrt((1-pan)*.5f);r=amplitude*std::sqrt((1+pan)*.5f);
        float d=distance(listener,position),clear=std::pow(std::max(0.f,1.f-d/position.range),1.5f);
        float original=acousticGain(d,frame.range,std::max(path[0],frame.cabinLoss));
        float outside=outdoorMusicGain(d,frame.range,path[0]);
        float attenuation=clear>0?(original+(outside-original)*outdoorAmount)/clear:0;
        // Audio-taper control: retain full output, give low slider settings room for conversation.
        // Propagation radius remains a separate server-authoritative linear setting.
        float level=std::clamp(frame.channel/100.f,0.f,1.f);
        float vol=level*level*path[2]*std::pow(.25f,frame.cabinLoss);
        l*=attenuation*vol;r*=attenuation*vol;
        float wet=std::min(1.f,std::max(path[1],frame.cabinLoss));
        float alpha=1.f-std::exp(-6.283185307f*std::max(550.f,1800.f/std::max(1.f,path[1]))/musicRate);
        // Cabin leakage gets a much darker two-pole response; clear music is untouched.
        if(frame.cabinLoss>0)alpha=std::min(alpha,1.f-std::exp(-6.283185307f*(350.f/std::max(1.f,frame.cabinLoss))/musicRate));
        for(int i=0;i<musicSamples;i++){
            float x=float(pcm[i]);bass+=.02585f*(x-bass);mid+=.3248f*(x-mid);
            switch(frame.code){
                case 1:x=(mid-bass*.8f)*1.1f;x=24000.f*std::tanh(x/24000.f);break;
                case 2:x=(x+bass*.8f)*.8f;break;
                case 3:x=(x-bass*.6f+(mid-bass)*.35f)*.85f;break;
                case 4:x=(x+(x-mid)*.6f)*.85f;break;
                default:break;
            }
            muffle+=alpha*(x-muffle);cabinMuffle+=alpha*(muffle-cabinMuffle);x+=((frame.cabinLoss>0?cabinMuffle:muffle)-x)*wet;float t=float(i+1)/musicSamples;
            sum[i*2]+=x*(left+(l-left)*t);sum[i*2+1]+=x*(right+(r-right)*t);
        }
        left=l;right=r;
    }
};
