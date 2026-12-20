// Executed by the existing native harness; no microphone or audible playback.
static void testMusic(const std::string& folder){
    using namespace fieldlink;
    require(musicListeningGain(0,1)==0&&musicListeningGain(1,0)==0&&musicListeningGain(1,1)==1&&musicListeningGain(.5f,.5f)==.0625f,"Personal/master music gain failed");
    {MusicClient controls;std::istringstream master("0 0"),one("1 0.2"),two("2 0"),invalid("1 2");
     require(controls.musicCommand("volume",master)=="OK"&&controls.musicCommand("volume",one)=="OK"&&controls.musicCommand("volume",two)=="OK","Local controls rejected");
     bool rejected=false;try{controls.musicCommand("volume",invalid);}catch(...){rejected=true;}require(rejected,"Personal gain allowed amplification");}
    MusicPcm original{};for(int i=0;i<musicSamples;i++)original[i]=int16_t(12000*std::sin(i*.0576));
    Frame frame;musicEncode(original,frame);auto decoded=musicDecode(frame);double noise=0,signal=0;
    for(int i=40;i<musicSamples;i++){noise+=std::pow(double(original[i])-decoded[i],2);signal+=double(original[i])*original[i];}
    require(10*std::log10(signal/std::max(1.,noise))>25,"Music codec fidelity regression");
    {
        float previous=1;
        for(int d=0;d<=150;d++){
            float gain=outdoorMusicGain(float(d),100,0);
            require(gain>=0&&gain<=previous,"Outdoor fade not monotonic");previous=gain;
        }
        require(outdoorMusicGain(75,100,0)>.35f&&outdoorMusicGain(100,100,0)>0&&outdoorMusicGain(125,100,0)==0,"Outdoor fade band missing or unbounded");
        require(outdoorMusicGain(75,100,1)<outdoorMusicGain(75,100,0),"Outdoor barriers stopped attenuating");
        State ear;ear.active=true;Frame test=frame;test.x=110;test.range=100;test.channel=100;
        MusicFilter inside,outside;double inEnergy=0,outEnergy=0;
        for(int block=0;block<150;block++){
            std::array<float,musicSamples*2> a{},b{};inside.mix(ear,test,{0,0,1},a,false);outside.mix(ear,test,{0,0,1},b,true);
            if(block>100)for(size_t n=0;n<a.size();n++){inEnergy+=double(a[n])*a[n];outEnergy+=double(b[n])*b[n];}
        }
        require(inEnergy==0&&outEnergy>0,"Outdoor extension altered indoor range or remained silent");
        for(float loss:{1.f,2.f,3.f}){
            MusicFilter before,after;test.x=10;test.cabinLoss=loss;
            for(int block=0;block<30;block++){
                std::array<float,musicSamples*2> a{},b{};before.mix(ear,test,{2,2,.64f},a,false);after.mix(ear,test,{2,2,.64f},b,true);
                require(a==b,"Outdoor flag changed cabin muffling");
            }
        }
        std::cout<<"PASS: outdoor fade band, retained barriers, unchanged indoor range and identical cabin muffling.\n";
    }
    {
        State ear;ear.active=true;Frame source=frame;source.x=10;source.range=100;source.channel=100;
        std::array<float,3> bend{-40,0,0},beyond{-130,0,0};MusicFilter routed,distantRoute;
        for(int block=0;block<200;block++){
            std::array<float,musicSamples*2> a{},b{};
            routed.mix(ear,source,{.4f,.6f,.6f},a,true,&bend);
            distantRoute.mix(ear,source,{.4f,.6f,.6f},b,true,&beyond);
            if(block>150)require(std::all_of(b.begin(),b.end(),[](float x){return x==0;}),"Long path bypassed delivery range");
        }
        require(routed.left>routed.right&&routed.pan<-.99f,"Music did not arrive from final corner");
        MusicFilter insideA,insideB;
        for(int block=0;block<30;block++){
            std::array<float,musicSamples*2> a{},b{};
            insideA.mix(ear,source,{2,2,.64f},a,false);
            insideB.mix(ear,source,{2,2,.64f},b,false,&bend);
            require(a==b,"Routed origin changed indoor playback");
        }
        std::cout<<"PASS: corner arrival direction, full path distance cutoff and unchanged indoor render.\n";
    }
    Frame silence;MusicPcm zero{};musicEncode(zero,silence);auto quiet=musicDecode(silence);require(std::abs(quiet.back())<20,"Music silence drift");
    State listener;listener.active=true;frame.x=10;frame.range=100;frame.channel=100;frame.code=0;
    {
        State ear;ear.active=true;Frame audio=frame;audio.channel=100;audio.range=100;
        MusicFilter cabin,nearby,stationary;double lastPan=0;
        for(int n=0;n<60;n++){
            ear.x=float(n)*12;audio.x=ear.x+(n%2?8.f:-8.f);audio.clearCabin=1;
            std::array<float,musicSamples*2> mixed{};cabin.mix(ear,audio,{0,0,1},mixed);
            require(std::abs(cabin.left-cabin.right)<.00001&&cabin.left>.7,"Moving cabin music panned or faded from stale coordinates");
            ear.x=0;audio.clearCabin=0;audio.x=n%2?.05f:-.05f;mixed={};nearby.mix(ear,audio,{0,0,1},mixed);
            require(std::abs(nearby.pan)<.03f,"Near-listener jitter caused strong music panning");
            audio.x=10;mixed={};stationary.mix(ear,audio,{0,0,1},mixed);
            require(stationary.pan>=lastPan&&stationary.right>stationary.left,"Stationary right speaker reversed stereo direction");lastPan=stationary.pan;
        }
        require(stationary.pan>.99f,"Panning stabilization lost distant directionality");
        ear.dx=0;ear.dy=.00001f;audio.x=10;std::array<float,musicSamples*2> mixed{};stationary.mix(ear,audio,{0,0,1},mixed);
        require(stationary.pan>.99f,"Vertical camera direction destabilized music heading");
        std::cout<<"PASS: moving cabin remains centered, near-listener jitter bounded, stationary directional music stable and vertical heading retained.\n";
    }
    for(int eq=0;eq<5;eq++){MusicFilter filter;frame.code=eq;std::array<float,musicSamples*2> mix{};filter.mix(listener,frame,{0,0,1},mix);require(std::any_of(mix.begin(),mix.end(),[](float v){return std::abs(v)>1;}),"Silent music EQ");for(auto v:mix)require(std::isfinite(v),"Nonfinite EQ output");}
    {
        State ear;ear.active=true;ear.gain=1;Frame sample=frame;sample.x=0;sample.range=100;sample.code=0;
        auto energy=[&](int volume){sample.channel=volume;MusicFilter filter;std::array<float,musicSamples*2> mixed{};filter.mix(ear,sample,{0,0,1},mixed);double e=0;for(float v:mixed)e+=v*v;return e;};
        for(int eq=0;eq<5;eq++){
            sample.code=eq;auto full=energy(100),half=energy(50),low=energy(10),muted=energy(0);
            require(full>0&&std::abs(std::sqrt(half/full)-.25)<.001&&std::abs(std::sqrt(low/full)-.01)<.0001&&muted==0,"Speaker audio taper or mute failed for an EQ preset");
            double previous=0;for(int volume=0;volume<=100;volume+=10){auto current=energy(volume);require(current>=previous,"Nonmonotonic speaker volume");previous=current;}
        }
        sample.code=0;sample.x=10;sample.cabinLoss=0;double clear=energy(100);
        for(int loss=1;loss<=3;loss++){sample.cabinLoss=float(loss);double muffled=energy(100);require(muffled<clear,"Cabin leakage did not attenuate rendered audio");clear=muffled;}
        auto toneEnergy=[&](float frequency,float loss){
            MusicFilter filter;Frame tone;MusicPcm input{};tone.range=100;tone.channel=100;tone.code=0;tone.cabinLoss=loss;
            double result=0;
            for(int block=0;block<20;block++){
                for(int n=0;n<musicSamples;n++)input[n]=int16_t(10000*std::sin(6.283185307f*frequency*(block*musicSamples+n)/musicRate));
                musicEncode(input,tone);std::array<float,musicSamples*2> output{};filter.mix(ear,tone,{0,0,1},output);
                if(block>=10)for(float v:output)result+=v*v;
            }
            return result;
        };
        double low=toneEnergy(100,1)/toneEnergy(100,0),high=toneEnergy(2000,1)/toneEnergy(2000,0);
        require(low<.07&&high<low*.01,"Cabin leakage is too loud or insufficiently low-pass filtered");
        std::cout<<"PASS: five EQs, 10 percent control gives 1 percent amplitude, 50 gives 25, mute and monotonic volume.\n";
    }
    {
        MusicSource source;bool invalid=false;try{source.setFolder("https://example.invalid/music");}catch(...){invalid=true;}require(invalid,"Remote music URL allowed");
        source.setFolder(folder);for(int i=0;i<200&&source.list()=="[]";i++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
        require(source.list()!="[]","MP3 library was not scanned");
        source.select(1,0,1);source.gate(true);Frame first;bool got=false;
        for(int i=0;i<300&&!got;i++){got=source.take(first);std::this_thread::sleep_for(std::chrono::milliseconds(10));}
        if(!got)std::cerr<<source.status()<<'\n';require(got,"MP3 did not decode into music frames");
        source.gate(false);std::this_thread::sleep_for(std::chrono::milliseconds(60));Frame paused;require(!source.take(paused),"Music advanced during pause");
        source.gate(true);got=false;for(int i=0;i<100&&!got;i++){got=source.take(first);std::this_thread::sleep_for(std::chrono::milliseconds(5));}require(got,"Music did not resume");
        source.stop();require(!source.take(first),"Music survived stop");
    }
    {
        auto fixture=std::filesystem::current_path()/"work"/("speaker-playlist-fixture-"+std::to_string(now()));
        std::filesystem::create_directories(fixture/"Rock");std::filesystem::create_directories(fixture/"Ambient");
        std::filesystem::create_directories(fixture/"Empty");std::filesystem::create_directories(fixture/"Rock"/"Nested");
        std::filesystem::path example;
        for(const auto& e:std::filesystem::directory_iterator(folder)){auto ext=e.path().extension().wstring();std::transform(ext.begin(),ext.end(),ext.begin(),::towlower);if(ext==L".mp3"){example=e.path();break;}}
        require(!example.empty(),"Missing local MP3 fixture source");
        for(const auto& relative:{"loose.mp3","Rock/same.mp3","Ambient/same.MP3","Rock/Nested/hidden.mp3"})std::filesystem::copy_file(example,fixture/relative,std::filesystem::copy_options::overwrite_existing);
        MusicSource library;library.setFolder(utf8(fixture.c_str()));
        for(int i=0;i<300&&library.playlistList()=="[]";i++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
        require(library.playlistList()=="[\"Main folder\",\"Ambient\",\"Empty\",\"Rock\"]","Folder names/order or empty/nested directory handling failed");
        require(library.list(0)=="[\"loose\"]"&&library.list(1)=="[\"same\"]"&&library.list(3)=="[\"same\"]","Playlist tracks mixed");
        require(library.list(1,true)=="[1]"&&library.list(3,true)=="[2]","Duplicate filenames lost distinct native indices");
        require(library.list(-2)=="[]"&&library.list(99)=="[]","Invalid playlist index");
        require(library.count(-1)=="1"&&library.list(-1)=="[\"loose\"]","Identical songs were not collapsed in My Music");
        library.createPlaylist("Roadtrip");
        for(int n=0;n<300&&library.playlistList().find("Roadtrip")==std::string::npos;n++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
        require(std::filesystem::is_directory(fixture/"Roadtrip"),"Create playlist did not make folder");
        library.addToPlaylist(0,"Roadtrip");library.addToPlaylist(0,"Roadtrip");
        require(std::filesystem::exists(fixture/"loose.mp3")&&std::filesystem::file_size(fixture/"Roadtrip"/"loose.mp3")==std::filesystem::file_size(example),"Playlist copy moved or changed original");
        for(const auto& name : {"../escape","AUX","bad/name","trailing.","C:\\escape"}){bool rejected=false;try{library.createPlaylist(name);}catch(...){rejected=true;}require(rejected,"Unsafe playlist folder accepted");}
        library.select(3,2,10);library.gate(true);Frame pcm;bool got=false;for(int i=0;i<300&&!got;i++){got=library.take(pcm);std::this_thread::sleep_for(std::chrono::milliseconds(10));}require(got,"Subfolder MP3 not decoded");
        library.gate(false);auto before=library.timing();library.retarget(3,4);auto after=library.timing();require(before.substr(before.find(','))==after.substr(after.find(',')),"Handoff changed timing or track");
        library.retarget(4,3);library.seek(.2);require(library.timing().find("0.200000")!=std::string::npos,"Seek cursor did not update");library.gate(true);
        got=false;for(int n=0;n<300&&!got;n++){got=library.take(pcm);std::this_thread::sleep_for(std::chrono::milliseconds(5));}require(got&&pcm.emitter==3,"Seek/handoff stopped decoder");
        library.list(1);library.playlistList();require(library.status().find("[3,")==0,"Browsing changed source speaker");
        library.addCurrent(3,"Roadtrip");require(std::filesystem::exists(fixture/"Roadtrip"/"same.mp3"),"Current track was not copied");
        bool denied=false;try{library.addCurrent(4,"Roadtrip");}catch(...){denied=true;}require(denied,"Copied another emitter's current track");
        denied=false;try{library.deletePlaylist("Rock");}catch(...){denied=true;}require(denied&&std::filesystem::exists(fixture/"Rock"/"Nested"/"hidden.mp3"),"Nested content was removed");
        library.deletePlaylist("Roadtrip");require(!std::filesystem::exists(fixture/"Roadtrip")&&std::filesystem::exists(fixture/"same.mp3")&&std::filesystem::file_size(fixture/"same.mp3")==std::filesystem::file_size(example),"Deletion lost playlist songs");
        library.deletePlaylist("Empty");require(!std::filesystem::exists(fixture/"Empty"),"Empty playlist was not removed");
        {auto beforeRescan=library.list(-1,true);
         std::filesystem::copy_file(example,fixture/"rescan-added.mp3");library.rescan();
         bool refreshed=false;for(int i=0;i<300;i++){if(library.list(0).find("rescan-added")!=std::string::npos){refreshed=true;break;}std::this_thread::sleep_for(std::chrono::milliseconds(10));}
         require(refreshed,"Explicit library rescan did not discover new file");
         require(library.list(-1,true)==beforeRescan,"Rescan duplicate changed My Music stable indices");}
        library.createPlaylist("Collision");std::filesystem::copy_file(example,fixture/"Collision"/"same.mp3");{std::ofstream changed(fixture/"same.mp3",std::ios::binary|std::ios::trunc);changed<<"different contents";}
        library.deletePlaylist("Collision");bool preserved=false;for(const auto& e:std::filesystem::directory_iterator(fixture)){if(e.is_regular_file()&&e.path().filename().wstring().find(L"same_")==0&&e.file_size()==std::filesystem::file_size(example))preserved=true;}
        require(preserved&&std::filesystem::file_size(fixture/"same.mp3")==18,"Same-name destination was overwritten");
        for(const auto& name:{"../escape","Main folder"}){denied=false;try{library.deletePlaylist(name);}catch(...){denied=true;}require(denied,"Unsafe playlist deletion accepted");}
        std::cout<<"PASS: current-song copy, safe playlist deletion, empty folders, collision preservation and nested/path protections.\n";

        std::cout<<"PASS: named folder playlists, loose files, sorted tracks, duplicate filenames, empty/nested exclusions, index bounds and subfolder decoding.\n";
    }
    Relay relay(true);relay.start(19989);auto akey=relay.grant(201),bkey=relay.grant(202);Key a(unhex(akey)),b(unhex(bkey));
    SOCKET tx=socketAt(0),rx=socketAt(0);sockaddr_in endpoint{};endpoint.sin_family=AF_INET;endpoint.sin_port=htons(19989);inet_pton(AF_INET,"127.0.0.1",&endpoint.sin_addr);
    auto wait=[&](SOCKET sock,Key& key,uint32_t type,int duration,Frame* returned=nullptr){auto end=now()+duration;while(now()<end){Bytes wire;sockaddr_in from{};if(receive(sock,wire,from)){Header h;Frame f;if(key.open(wire,h,f)&&h.type==type){if(returned)*returned=f;return true;}}std::this_thread::sleep_for(std::chrono::milliseconds(2));}return false;};
    Header hello;hello.id=201;hello.sequence=1;send(tx,endpoint,a.seal(hello,Frame{}));hello.id=202;send(rx,endpoint,b.seal(hello,Frame{}));require(wait(tx,a,2,500)&&wait(rx,b,2,500),"Music session handshake");
    State source;source.active=true;source.x=5000;source.updated=now();listener.x=10;listener.updated=now();relay.update(201,source);relay.update(202,listener);
    State speaker;speaker.x=0;uint64_t sequence=1;
    auto sendMusic=[&](uint32_t emitter){Frame f=frame;f.emitter=emitter;f.x=99999;f.channel=999;Header h;h.id=201;h.type=11;h.sequence=++sequence;send(tx,endpoint,a.seal(h,f));};
    sendMusic(1);require(!wait(rx,b,11,80),"Unauthorized music relayed");
    relay.musicGrant(1,201,speaker,1,2);sendMusic(1);Frame heard;require(wait(rx,b,11,500,&heard),"Authorized remote-source music missing");require(heard.x==0&&heard.channel==100&&heard.code==2,"Untrusted music metadata accepted");require(relay.musicActivity()=="[1]","Music AI activity missing");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));listener.x=126;listener.updated=now();relay.update(202,listener);sendMusic(1);require(!wait(rx,b,11,80),"Music beyond bounded outdoor band");
    listener.x=63;listener.updated=now();relay.update(202,listener);relay.musicGrant(1,201,speaker,.5f,0);sendMusic(1);require(!wait(rx,b,11,80),"Music volume range ignored");
    relay.musicGrant(1,202,speaker,1,0);sendMusic(1);require(!wait(rx,b,11,80),"Wrong player sourced a speaker");
    relay.musicGrant(1,201,speaker,1,0);relay.musicGrant(1,0,speaker,0,0);sendMusic(1);require(!wait(rx,b,11,80),"Music played after pause revocation");
    speaker.vehicle="test-vehicle";speaker.cabin=1;speaker.exposed=false;listener.vehicle="test-vehicle";listener.x=200;listener.updated=now();relay.update(202,listener);
    relay.musicGrant(1,201,speaker,1,0,true,false);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.clearCabin&&heard.x==200,"Cabin music not delivered to occupant");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));listener.vehicle="-";listener.x=10;listener.updated=now();relay.update(202,listener);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.cabinLoss==1&&!heard.clearCabin,"Enclosed cabin leakage was not muffled");
    for(int mode : {0,2,3,4}){speaker.cabin=mode;relay.musicGrant(1,201,speaker,1,0,true,false);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.cabinLoss==((mode==0||mode==4)?0:mode),"Open/armored/aircraft cabin leakage mismatch");}
    speaker.cabin=1;
    listener.x=51;listener.updated=now();relay.update(202,listener);relay.musicGrant(1,201,speaker,1,0,true,false);sendMusic(1);require(!wait(rx,b,11,80),"Cabin leakage exceeded 50 m");
    listener.x=26;listener.updated=now();relay.update(202,listener);relay.musicGrant(1,201,speaker,.5f,0,true,false);sendMusic(1);require(!wait(rx,b,11,80),"Half-volume cabin leakage exceeded 25 m");
    listener.x=10;listener.updated=now();relay.update(202,listener);
    for(float opening : {0.f,.5f,1.f,0.f}){relay.musicGrant(1,201,speaker,1,0,true,false,opening);sendMusic(1);require(wait(rx,b,11,500,&heard)&&std::abs(heard.cabinLoss-(1-opening))<.001,"Door/window changes did not update cabin leakage");}
    relay.musicGrant(1,201,speaker,1,0,true,true);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.x==0&&heard.cabinLoss==0,"Exterior vehicle music missing");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));listener.vehicle="test-vehicle";listener.updated=now();relay.update(202,listener);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.clearCabin,"Outside mode lost cabin playback");
    std::this_thread::sleep_for(std::chrono::milliseconds(20));listener.vehicle="-";listener.x=251;listener.updated=now();relay.update(202,listener);sendMusic(1);require(!wait(rx,b,11,80),"Exterior vehicle music exceeded range");
    listener.x=175;listener.updated=now();relay.update(202,listener);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.range==200,"Full vehicle volume did not reach 175 m");
    relay.musicGrant(1,201,speaker,.5f,0,true,true);sendMusic(1);require(!wait(rx,b,11,80),"Half vehicle volume exceeded 100 m");
    listener.x=110;listener.updated=now();relay.update(202,listener);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.range==100,"Outdoor fade-band packets missing");
    listener.x=75;listener.updated=now();relay.update(202,listener);sendMusic(1);require(wait(rx,b,11,500,&heard)&&heard.range==100&&heard.channel==50,"Half vehicle volume metadata mismatch");
    relay.musicGrant(1,201,speaker,0,0,true,true);sendMusic(1);require(!wait(rx,b,11,80),"Muted vehicle transmitted music");
    speaker.vehicle="-";speaker.cabin=0;speaker.exposed=true;listener.x=10;listener.updated=now();relay.update(202,listener);
    std::cout<<"PASS: vehicle cabin leakage, forced open-vehicle exterior, occupant playback, simultaneous exterior/cabin delivery and exterior range.\n";
    // Emulate WAN delivery batching: six consecutive 20 ms frames arrive together.
    std::this_thread::sleep_for(std::chrono::milliseconds(220));
    listener.updated=now();relay.update(202,listener);relay.musicGrant(1,201,speaker,1,0);
    for(int i=0;i<6;i++)sendMusic(1);
    int delivered=0;for(int i=0;i<6;i++)if(wait(rx,b,11,150))++delivered;
    require(delivered==6,"Relay discarded valid music frames arriving in a WAN burst");
    std::cout<<"PASS: all six batched WAN music frames forwarded without minimum-spacing drops.\n";
    relay.musicGrant(1,201,speaker,1,0);relay.revoke(201);sendMusic(1);require(!wait(rx,b,11,80),"Disconnected source music relayed");
    auto selfKey=relay.grant(203);MusicClient self;self.start("localhost",19989,203,selfKey,false);
    auto command=[&](const std::string& op,const std::string& args=""){std::istringstream in(args);return self.musicCommand(op,in);};
    command("folder",folder);
    for(int i=0;i<300&&command("list")=="[]";i++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
    command("select","2 0 1");command("gate","1");
    State selfState;selfState.active=true;selfState.hearing=true;selfState.x=1;
    bool heardSelf=false;
    for(int i=0;i<150&&!heardSelf;i++){
        selfState.updated=now();self.update(selfState);relay.update(203,selfState);relay.musicGrant(2,203,speaker,1,0);
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
        heardSelf=self.sourceList().find("16777218")!=std::string::npos;
    }
    if(!heardSelf)std::cerr<<command("status")<<" "<<command("diagnostics")<<" "<<self.status()<<'\n';
    require(heardSelf,"Real music client did not receive its own speaker via relay");
    std::cout<<"PASS: real music source/client MP3 to relay and back to its own listener, "<<command("diagnostics")<<" (audio device intentionally disabled).\n";
    AudioSequences clocks;ClipBuffer recording;
    for(int i=0;i<100;i++){
        Frame speech;speech.audioSequence=clocks.nextVoice();speech.pcm.fill(42);recording.insert(speech);
    }
    for(int i=0;i<100;i++)require(recording.frames[i].pcm[0]==42,"Music inserted gaps in voice recording slots");
    self.stop();
    // Real WASAPI rendering, but silent samples and an invalid microphone prevent audible output/capture.
    MusicClient renderer;renderer.start("127.0.0.1",19989,205,relay.grant(205),true,"missing-test-input","default");
    Key feeder(unhex(relay.grant(206)));SOCKET feed=socketAt(0);uint64_t feedSequence=0;
    Relay voiceRelay;voiceRelay.start(19990);Client voiceClient;voiceClient.start("127.0.0.1",19990,205,voiceRelay.grant(205),false);
    Key voiceKey(unhex(voiceRelay.grant(206)));SOCKET voiceFeed=socketAt(0);auto voiceEndpoint=endpoint;voiceEndpoint.sin_port=htons(19990);uint64_t voiceSequence=0;
    RadioState radio;radio.active=true;radio.primary=1110;radio.updated=now();voiceRelay.model(0,5000);
    uint64_t countMixed=0,countReceived=0,unused=0;std::string diagnostic;
    for(int i=0;i<100;i++){
        selfState.updated=now();renderer.update(selfState);relay.update(205,selfState);relay.update(206,selfState);
        selfState.updated=now();voiceClient.update(selfState);voiceRelay.update(205,selfState);voiceRelay.update(206,selfState);radio.updated=now();voiceClient.updateRadio(radio);voiceRelay.updateRadio(205,radio);voiceRelay.updateRadio(206,radio);
        relay.musicGrant(3,206,speaker,1,0);
        Header h;h.id=206;h.type=11;h.sequence=++feedSequence;Frame silent;musicEncode(MusicPcm{},silent);silent.emitter=3;send(feed,endpoint,feeder.seal(h,silent));
        // Send an authenticated voice packet to the music port: it must never forward.
        h.type=1;h.sequence=++feedSequence;send(feed,endpoint,feeder.seal(h,Frame{}));
        h.type=(i%2)?1:4;h.sequence=++voiceSequence;send(voiceFeed,voiceEndpoint,voiceKey.seal(h,Frame{}));
        renderer.occlusion(16777219,0);
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    std::istringstream noargs;diagnostic=renderer.musicCommand("diagnostics",noargs);
    std::istringstream counts(diagnostic.substr(diagnostic.find(',')+1));char comma;counts>>unused>>comma>>countReceived>>comma>>countMixed;
    require(diagnostic.find("[true,")==0,"Silent rendering test needs a working Windows default output");
    require(countReceived>20&&countMixed>20,"Music output buffer stayed full of silence instead of mixing received frames");
    require(renderer.connected()&&voiceClient.connected()&&voiceClient.rx()>30,"Music rendering disrupted concurrent voice/radio reception");
    require(countReceived<=100,"Music relay accepted voice packets");
    auto voiceBefore=voiceClient.rx();
    for(int i=0;i<10;i++){Header h;h.id=206;h.type=11;h.sequence=++voiceSequence;Frame f;f.emitter=3;send(voiceFeed,voiceEndpoint,voiceKey.seal(h,f));}
    std::this_thread::sleep_for(std::chrono::milliseconds(150));require(voiceClient.rx()<=voiceBefore+2,"Voice relay accepted music packets");
    renderer.stop();closesocket(feed);
    std::cout<<"PASS: independent voice sequence during music; real silent WASAPI music rendering with concurrent proximity/radio transport.\n";

    MusicClient unavailable;unavailable.start("127.0.0.1",19989,204,relay.grant(204),true,"missing-test-input","missing-test-output");
    std::string failure;
    for(int i=0;i<150;i++){std::istringstream in;failure=unavailable.musicCommand("diagnostics",in);if(failure.find("Selected playback device")!=std::string::npos)break;std::this_thread::sleep_for(std::chrono::milliseconds(10));}
    require(failure.find("Selected playback device")!=std::string::npos,"Music output failure hidden from UI");unavailable.stop();
    auto before=voiceClient.rx();relay.stop();
    for(int i=0;i<35;i++){selfState.updated=now();voiceClient.update(selfState);voiceRelay.update(205,selfState);voiceRelay.update(206,selfState);Header h;h.id=206;h.type=1;h.sequence=++voiceSequence;send(voiceFeed,voiceEndpoint,voiceKey.seal(h,Frame{}));std::this_thread::sleep_for(std::chrono::milliseconds(20));}
    require(voiceClient.connected()&&voiceClient.rx()>before+10,"Music relay shutdown disrupted voice");voiceClient.stop();voiceRelay.stop();closesocket(voiceFeed);
    std::cout<<"PASS: missing music output device exposes actionable error without microphone or audible playback.\n";
    closesocket(tx);closesocket(rx);relay.stop();
    std::cout<<"PASS: MP3 library/decode, local-only path, codec fidelity, five EQs, pause/resume/stop, authenticated music routing, distant source, trusted position/volume/EQ, range, AI activity and disconnect/revocation. No microphone or audible playback.\n";
}
