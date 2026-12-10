// Gameplay interference geometry. Coordinates and policies arrive only from the game server.
struct Jammer {
    float x=0,y=0,range=5000,bearing=0,warmup=0;
    int low=300,high=5120;
    bool directional=false;
    uint64_t updated=0;
};
static float jammerLoss(const Jammer& j,float ax,float ay,float bx,float by,int channel){
    if(channel<j.low||channel>j.high||j.warmup<=0)return 0;
    float dx=bx-ax,dy=by-ay,ox=ax-j.x,oy=ay-j.y;
    float reach=j.range*j.warmup,enter=0,leave=1;
    auto clip=[&](float value,float delta){
        if(std::abs(delta)<1e-6f)return value>=0;
        float t=-value/delta;
        if(delta>0)enter=std::max(enter,t);else leave=std::min(leave,t);
        return enter<=leave;
    };
    float metres=0,angleGain=1;
    if(j.directional){
        float radians=j.bearing*3.14159265359f/180.f;
        float sx=std::sin(radians),sy=std::cos(radians);
        float along=ox*sx+oy*sy,across=ox*sy-oy*sx;
        float da=dx*sx+dy*sy,dc=dx*sy-dy*sx,slope=1000.f/j.range;
        if(!clip(along,da)||!clip(reach-along,-da)||!clip(slope*along-across,slope*da-dc)||!clip(slope*along+across,slope*da+dc))return 0;
        metres=std::min(along+da*enter,along+da*leave);
        float length=std::hypot(dx,dy);
        // Within 15 degrees of perpendicular passes; the next 5 degrees blend smoothly.
        if(length>1e-4f)angleGain=std::clamp((std::abs(da)/length-.258819045f)/(.342020143f-.258819045f),0.f,1.f);
    }else{
        float length2=dx*dx+dy*dy;
        float t=length2>1e-6f?std::clamp(-(ox*dx+oy*dy)/length2,0.f,1.f):0.f;
        metres=std::hypot(ox+t*dx,oy+t*dy);
        if(metres>reach)return 0;
    }
    float core=std::min(j.range,j.directional?10000.f:5000.f);
    float strength=metres<=core?1.f:std::clamp((j.range-metres)/(j.range-core),0.f,1.f);
    return strength*j.warmup*angleGain;
}
