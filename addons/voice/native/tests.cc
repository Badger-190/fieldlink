// No microphone access: synthetic frames exercise the encrypted relay and spatial math.
#include "fieldlink.cc"
#include <iostream>
static void require(bool pass,const char* message){if(!pass)throw std::runtime_error(message);}
#include "../../speaker/native/music_tests.hpp"
#include "../../broadcast/native/station_tests.hpp"
int main(int argc,char** argv){
    if(argc>1 && std::string(argv[1])=="--plans") {
      auto folder=std::filesystem::temp_directory_path()/("fieldlink-plan-tests-"+std::to_string(GetCurrentProcessId()));
      try {
       fieldlink_plans::Store store(folder);
       require(store.command("planfile_open Absent")=="MISSING","Missing plan not reported");
       std::string payload(15000,'4');payload.replace(800,9,"[1,2,3,4]");
       store.command("planfile_begin Test Plan");for(size_t i=0;i<payload.size();i+=3000)store.command("planfile_chunk "+payload.substr(i,3000));store.command("planfile_commit");
       fieldlink_plans::Store reopened(folder);auto size=std::stoul(reopened.command("planfile_open Test Plan"));std::string loaded;
       for(size_t i=0;i<size;i+=3000)loaded+=reopened.command("planfile_read "+std::to_string(i));require(loaded==payload,"Portable restart roundtrip failed");
       std::ifstream f(folder/"Test Plan.flop",std::ios::binary);std::string raw((std::istreambuf_iterator<char>(f)),{});f.close();require(raw==payload,"Export is not portable plaintext");
       store.command("planfile_list");require(store.command("planfile_read 0").find("Test Plan")!=std::string::npos,"File missing from list");
       store.command("planfile_begin Test Plan");store.command("planfile_chunk replacement");bool rejected=false;try{store.command("planfile_commit");}catch(...){rejected=true;}require(rejected,"Implicit overwrite accepted");
       store.command("planfile_open Test Plan");require(store.command("planfile_read 0")==payload.substr(0,3000),"Rejected overwrite damaged file");
       store.command("planfile_replace Test Plan");store.command("planfile_chunk replacement");store.command("planfile_commit");require(std::filesystem::exists(folder/"Test Plan.flop.bak"),"Replacement backup missing");
       for(const auto* name:{"../escape","..\\escape","C:escape","CON","NUL","COM1","quote\"","trailing ",""}){rejected=false;try{store.command(std::string("planfile_begin ")+name);}catch(...){rejected=true;}require(rejected,"Unsafe filename accepted");}
       std::filesystem::create_directory(folder/"Directory.flop");rejected=false;try{store.command("planfile_open Directory");}catch(...){rejected=true;}require(rejected,"Directory accepted as file");
       store.command("planfile_begin Huge");rejected=false;try{store.command("planfile_chunk "+std::string(8*1024*1024+1,'x'));}catch(...){rejected=true;}require(rejected,"Oversize file accepted");
       store.command("planfile_open Test Plan");rejected=false;try{store.command("planfile_read 99999999");}catch(...){rejected=true;}require(rejected,"Invalid offset accepted");
       std::filesystem::remove_all(folder);std::cout<<"PASS: portable plan roundtrip, restart, plaintext, listing, atomic overwrite, backup, unsafe names and bounds\n";return 0;
      }catch(const std::exception& ex){std::cerr<<ex.what()<<'\n';return 1;}
    }
    if(argc>1 && std::string(argv[1])=="--saves") {
      auto folder=std::filesystem::temp_directory_path()/("fieldlink-save-tests-"+std::to_string(GetCurrentProcessId()));
      try {
       fieldlink_save::Store store(folder);
       require(store.command("save_open settings")=="MISSING","Missing file not reported");
       std::string payload(12000,'7');payload.replace(500,8,"[1,2,3]");
       store.command("save_begin settings");for(size_t i=0;i<payload.size();i+=3000)store.command("save_chunk "+payload.substr(i,3000));
       require(store.command("save_commit")=="OK","Save failed");
       auto length=std::stoul(store.command("save_open settings"));std::string loaded;
       for(size_t i=0;i<length;i+=3000)loaded+=store.command("save_read "+std::to_string(i));
       require(loaded==payload,"Chunked roundtrip failed");
       auto file=folder/"73657474696e6773.flsave";
       std::ifstream raw(file,std::ios::binary);std::string encrypted((std::istreambuf_iterator<char>(raw)),{});raw.close();
       require(encrypted.find(payload)==std::string::npos,"Plaintext saved");
       store.command("save_begin settings");store.command("save_chunk replacement");store.command("save_commit");
       require(std::filesystem::exists(folder/"73657474696e6773.flsave.bak"),"Backup missing");
       fieldlink_save::Store reopened(folder);require(reopened.command("save_open settings")=="11","Fresh instance load failed");
       require(reopened.command("save_read 0")=="replacement","Replacement mismatch");
       store.command("save_begin ../outside");store.command("save_chunk safe");store.command("save_commit");
       require(std::filesystem::exists(folder/"2e2e2f6f757473696465.flsave"),"Name escaped save directory");
       {std::ofstream bad(file,std::ios::binary|std::ios::trunc);bad<<"corrupt";}
       bool rejected=false;try{store.command("save_open settings");}catch(...){rejected=true;}require(rejected,"Corrupt save accepted");
       require(std::filesystem::exists(folder/"73657474696e6773.flsave.bak"),"Read failure destroyed backup");
       rejected=false;try{store.command("save_begin "+std::string(97,'x'));}catch(...){rejected=true;}require(rejected,"Unbounded save name");
       store.command("save_begin large");rejected=false;try{store.command("save_chunk "+std::string(1048577,'x'));}catch(...){rejected=true;}require(rejected,"Unbounded payload");
       std::filesystem::remove_all(folder);std::cout<<"PASS: encrypted save roundtrip, chunking, restart, atomic replacement, backup, path isolation, corruption and bounds\n";return 0;
      }catch(const std::exception& ex){std::cerr<<ex.what()<<'\n';return 1;}
    }
    using namespace fieldlink;
    try {
        runtime();
        if(argc>2&&std::string(argv[1])=="--broadcast"){testBroadcast(argv[2]);return 0;}
        {
            RadioPath spectrum;spectrum.update(500,1000,2500);
            require(spectrum.sample(1000,300)==500&&spectrum.sample(1000,5120)==2500,"Frequency endpoint calibration failed");
            require(spectrum.sample(1000,1000)>500&&spectrum.sample(1000,1000)<2500,"Tuned frequency interpolation failed");
            require(spectrum.targetAt(5120)==2500,"Tower frequency policy failed");
            spectrum.update(1000,1100,3000);float low=spectrum.sample(1450,300),high=spectrum.sample(1450,5120);
            require(std::abs(high-low-2000)<.01f,"Simultaneous channels share smoothing incorrectly");
            spectrum.update(0,6000,0);require(spectrum.sample(6000,5120)==0,"Stale high-frequency penalty survived refresh");
            RadioPath slow,fast;
            slow.update(0,1000);fast.update(0,1000);
            slow.update(6000,1100);fast.update(6000,1100);
            for(uint64_t t=1120;t<=2100;t+=20)fast.sample(t);
            float sparse=slow.sample(2100),dense=fast.sample(2100);
            require(std::abs(sparse-dense)<.02f,"Radio fade depends on packet cadence");
            for(int n=0;n<100;n++)require(fast.sample(2100)==dense,"Repeated receiver advanced path fade");
            require(sparse>5600&&sparse<6000,"Radio obstruction failed to settle smoothly");
            slow.update(0,2100);float recovered=slow.sample(2450);
            require(recovered>0&&recovered<sparse,"Clear radio path did not recover gradually");
            slow.update(7000,6000);require(slow.sample(6000)==7000,"Stale path reused old clear signal");
            RadioPath first;first.update(8000,1000);require(first.sample(1000)==8000,"Initial blocked radio path leaked clear audio");
            std::cout<<"PASS: elapsed-time radio fades, duplicate listeners, recovery and stale/initial paths.\n";
        }

        require(resolveServerAddress("127.0.0.1").s_addr==htonl(INADDR_LOOPBACK),"Literal IPv4 resolution failed");
        require(resolveServerAddress("localhost").s_addr==htonl(INADDR_LOOPBACK),"Hostname IPv4 resolution failed");
        for(auto invalid:{"", "https://voice.example.com", "host:9988", "bad host", "voice\\example.com"}){
            bool rejected=false;try{resolveServerAddress(invalid);}catch(const std::exception&){rejected=true;}
            require(rejected,"Malformed server address accepted");
        }
        if(argc>1&&std::string(argv[1])=="--game-capture-probe"){
            ComScope com;Playback remote;remote.open("default");
            require(audio_host::remoteStreams==1&&audio_host::localStreams==0,"Automatic audio helper did not establish separated playback");
            Playback music;music.open("default",48000);require(audio_host::remoteStreams==2,"Music did not use separated playback");
            GameAudioCapture capture;capture.open();LocalPlayback game;game.open("default");
            double totals[2]{};uint64_t position=0;
            for(int phase=0;phase<2;phase++){
                auto start=now(),next=start;
                while(now()-start<1000){
                    while(remote.queued()<6){std::array<int16_t,samples*2> block{};for(int i=0;i<samples;i++){auto value=int16_t(500*std::sin(6.283185307*1000*double(position++)/sampleRate));block[i*2]=block[i*2+1]=value;}remote.append(block);}
                    while(game.queued()<6){std::array<int16_t,samples*2> block{};if(phase)for(int i=0;i<samples;i++){auto value=int16_t(500*std::sin(6.283185307*600*double(position++)/sampleRate));block[i*2]=block[i*2+1]=value;}game.append(block);}
                    remote.pump();game.pump();capture.drain(true);
                    while(music.queued()<6){std::array<int16_t,1920> block{};for(int i=0;i<960;i++){auto value=int16_t(500*std::sin(6.283185307*1400*double(position++)/48000));block[i*2]=block[i*2+1]=value;}music.append(block);}music.pump();
                    if(now()>=next){next+=20;std::array<int16_t,samples> block{};capture.mix(block,1);if(now()-start>250)for(auto v:block)totals[phase]+=double(v)*v;}
                    Sleep(2);
                }
            }
            require(totals[1]>100000,"Actual process audio was not captured");
            require(totals[0]<totals[1]*.01,"Separated Fieldlink playback leaked into process capture");
            std::cout<<"PASS: automatic helper, real process audio capture and playback exclusion. Energies "<<totals[0]<<" / "<<totals[1]<<'\n';return 0;
        }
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
            State s;s.active=true;
            require(mouthActivity(s,true,true,false,false,false),"Proximity speech did not animate mouth");
            s.proximityTransmit=false;
            require(mouthActivity(s,true,true,true,false,false),"Radio-only speech did not animate mouth");
            require(mouthActivity(s,true,true,false,true,false),"Phone-only speech did not animate mouth");
            require(!mouthActivity(s,true,false,true,true,false),"Silent PTT animated mouth");
            require(!mouthActivity(s,true,true,false,false,false),"No transmit route animated mouth");
            s.proximityTransmit=true;s.intercomAll=true;
            require(mouthActivity(s,true,true,false,false,false),"Intercom speech did not animate mouth");
            require(!mouthActivity(s,true,false,false,false,false),"Silent all-call animated mouth");
            require(!mouthActivity(s,true,true,true,true,true),"Diagnostic playback animated mouth");
            s.microphone=false;require(!mouthActivity(s,true,true,true,true,false),"Muted microphone animated mouth");
            s.microphone=true;s.active=false;require(!mouthActivity(s,true,true,true,true,false),"Inactive player animated mouth");
            s.active=true;require(!mouthActivity(s,false,true,true,true,false),"Disconnected voice animated mouth");
            s.proximityTransmit=s.radioTransmit=false;require(!mouthActivity(s,true,true,true,true,false),"Denied voice policy animated mouth");
            std::cout<<"PASS: microphone-only mouth activity across proximity/intercom, radio and phone, silence, mute, policy and diagnostics.\n";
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
            State handset=foot;handset.vehicle=armor.vehicle;handset.cabin=2;handset.exposed=true;
            State crew=armor;crew.exposed=false;
            require(vehiclePath(handset,crew).intercom&&vehiclePath(crew,handset).intercom,"Infantry handset must join intercom in both directions");
            require(!vehiclePath(handset,foot).blocked&&!vehiclePath(handset,foot).intercom,"Handset physical speech must remain proximity outside");
            State otherCrew=crew;otherCrew.vehicle="different";
            require(vehiclePath(handset,otherCrew).blocked,"Handset leaked into other armor");
            handset=foot;require(vehiclePath(handset,crew).blocked,"Hangup retained intercom membership");
            mate=car;require(vehiclePath(car,mate).shared&&!vehiclePath(car,mate).intercom,"Car cabin is not clear");
            foot.x=1;require(vehiclePath(car,foot).loss==0,"Near-seat speech muffled");
            foot.x=2.25f;require(std::abs(vehiclePath(car,foot).loss-.5f)<.001f,"Doorway fade not gradual");
            foot.x=4;require(vehiclePath(car,foot).loss==1,"Distant cabin not muffled");
            car.cabin=0;require(vehiclePath(car,foot).loss==0,"Open buggy muffled");
            std::istringstream input("0 0 0 20 1 1 1 1 1:2 2 0");auto parsed=readState(input,false);
            require(parsed.vehicle=="1:2"&&parsed.cabin==2&&!parsed.exposed,"Vehicle state bridge parsing failed");
            State driver=crew,passenger=crew;passenger.intercomGroup=1;
            require(!vehiclePath(driver,passenger).intercom,"Crew leaked into passenger headset");
            require(vehiclePath(passenger,passenger).intercom,"Passenger network silent");
            driver.intercomAll=true;require(vehiclePath(driver,passenger).intercom,"All-call did not bridge networks");
            require(!vehiclePath(passenger,driver).intercom,"All-call changed receive membership");
            passenger.intercomConnected=false;require(!vehiclePath(driver,passenger).intercom,"Disconnected headset received all-call");
            passenger.intercomConnected=true;driver.intercomConnected=false;require(!vehiclePath(driver,crew).intercom,"Disconnected headset transmitted");
            State phone=crew;phone.intercomPhone=true;
            require(vehiclePath(phone,crew).intercom,"Phone lost crew link");
            require(vehiclePath(phone,passenger).blocked,"Phone entered passenger proximity path");
            State monitor=passenger;monitor.intercomGroup=2;require(vehiclePath(crew,monitor).intercom,"Zeus vehicle monitor missed crew");
            require(vehiclePath(passenger,monitor).intercom,"Zeus vehicle monitor missed passengers");
            std::istringstream extended("0 0 0 20 1 1 1 1 1:2 2 0 1 0 0 0.4 0");auto ic=readState(extended,false);
            require(ic.intercomGroup==1&&!ic.intercomConnected&&std::abs(ic.intercomGain-.4f)<.001f,"Intercom bridge fields failed");
            std::istringstream invalid("0 0 0 20 1 1 1 1 1:2 2 0 3 1 0 1 0");bool rejected=false;try{readState(invalid,false);}catch(...){rejected=true;}
            require(rejected,"Invalid intercom group accepted");
            Frame queued;queued.vehicle=vehicleToken(crew);queued.emitter=0;
            require(!receiveIntercom(passenger,queued),"Queued crew packet crossed networks");queued.emitter=2;
            require(receiveIntercom(passenger,queued),"All-call queue rejected");passenger.intercomConnected=false;
            require(!receiveIntercom(passenger,queued),"Queued audio survived disconnect");
            IntercomFilter filter;Frame f;std::array<float,samples*2> out{};
            for(int i=0;i<samples;i++)f.pcm[i]=int16_t(6000*std::sin(i*.2));filter.mix(f,out);
            float energy=0;for(int i=0;i<samples;i++){require(std::isfinite(out[i*2])&&out[i*2]==out[i*2+1],"Intercom stereo/filter invalid");energy+=std::abs(out[i*2]);}
            require(energy>1000,"Intercom silent");
            out.fill(0);filter.mix(f,out,0);require(std::all_of(out.begin(),out.end(),[](float v){return v==0;}),"Intercom gain zero not silent");
            std::cout<<"PASS: intercom crew/passenger groups, all-call, disconnect, phone, Zeus, bridge validation and gain.\n";
        }
        {
            Jammer j;j.warmup=1;j.range=5000;
            require(jammerPressure(j,6000,0,0,1110,false)==0,"Receiver outside area was jammed");
            require(jammerPressure(j,0,0,0,1110,false)==1,"Arcade core missing");
            require(std::abs(jammerPressure(j,3750,0,0,1110,false)-.5f)<.001f,"Arcade edge missing");
            require(jammerPressure(j,0,0,6000,1110,true)==0,"Realism ignored height");
            require(jammerPressure(j,0,0,0,1110,true,5000)==0,"Shielding ignored");
            require(jammedQuality(1,.8f,true)>jammedQuality(.3f,.8f,true),"Strong signal has no headroom");
            require(jammedQuality(.7f,0,true)==.7f,"Unjammed audio changed");
            j.low=300;j.high=999;require(jammerPressure(j,0,0,0,1110,false)==0,"Band isolation failed");
            require(jammerPressure(j,0,0,0,999,false)==1,"Band endpoint failed");
            j.high=5120;j.directional=true;
            require(jammerPressure(j,0,1000,0,1110,false)==1,"Directional forward failed");
            require(jammerPressure(j,0,-1000,0,1110,false)==0,"Directional rear leaked");
            require(jammerPressure(j,1200,1000,0,1110,false)==0,"Directional width leaked");
            j.bearing=90;require(jammerPressure(j,1000,0,0,1110,false)==1,"Rotated direction failed");
            j.warmup=.5f;require(jammerPressure(j,1000,0,0,1110,false)==.5f,"Warmup failed");
            j.warmup=0;require(jammerPressure(j,1000,0,0,1110,false)==0,"Stopped jammer active");
            JammingEnvelope slow,fast;slow.sample(0,1000);fast.sample(0,1000);
            float smooth=slow.sample(1,1350);for(uint64_t t=1050;t<=1350;t+=50)fast.sample(1,t);
            require(smooth>0&&smooth<1&&std::abs(smooth-fast.value)<.001f,"Smoothing depends on packet rate");
            JammingPath spectrum;spectrum.low=100;spectrum.high=1000;
            require(spectrum.at(300)==100&&std::abs(spectrum.at(5120)-1000)<.01f,"Jamming spectrum wrong");
            for(const auto* invalid:{"jammer 1 0 0 0 499 0 300 5120 0 1","jammer 1 0 0 0 10001 0 300 5120 0 1","jammer 1 0 0 0 5000 0 5120 300 0 1","jamming_policy 2 1","jamming_policy 0 -1","jamming_policy 1 3"}){
                bool refused=false;try{command(invalid);}catch(...){refused=true;}require(refused,"Malformed jamming bridge accepted");
            }
            for(const auto* invalid:{"999 -1 1110 -1 0.7 1 5000 5120","1000 -1 999 -1 0.7 1 5000 5120"}){
                bool refused=false;try{std::istringstream input(invalid);readRadio(input,false);}catch(...){refused=true;}require(refused,"Short-range lower limit bypassed");
            }
        }
        // Zeus receive routes never mutate the character/transmit state.
        {
            State body;body.active=true;body.x=1000;State talker;talker.x=5;
            ZeusListening z;z.mode=1;z.updated=now();z.camera.x=0;
            auto route=chooseListening(talker,20,body,z,now());
            require(route.audible&&route.index==1&&body.x==1000,"Camera listener moved body or missed local speech");
            talker.x=1005;require(!chooseListening(talker,20,body,z,now()).audible,"Camera-only heard body proximity");
            z.mode=2;z.hasSecondary=true;z.secondary=body;
            require(chooseListening(talker,20,body,z,now()).index==2,"Dual listener missed body speech");
            z.secondary.x=0;talker.x=5;require(chooseListening(talker,20,body,z,now()).index==1,"Overlap did not select one route");
            z.mode=3;z.secondary.vehicle="tank";z.secondary.cabin=2;talker.vehicle="tank";talker.cabin=2;
            route=chooseListening(talker,20,body,z,now());require(route.audible&&route.cabin.intercom&&route.index==2,"Selected vehicle intercom missing");
            z.updated=now()-1100;talker.vehicle="-";talker.cabin=0;talker.x=1005;
            require(chooseListening(talker,20,body,z,now()).index==0,"Expired observer did not restore body");
            z.mode=0;talker.x=5;require(!chooseListening(talker,20,body,z,now()).audible,"Disabled observer still heard camera");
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
        {
            State body;body.active=true;body.range=90;State emitter=body;ZeusListening dual;dual.mode=2;dual.updated=now();dual.hasSecondary=true;dual.camera=body;dual.camera.x=5;dual.secondary=body;dual.secondary.x=20;
            RouteHint hint;hint.updated=now();hint.strength={3,0};hint.volume={.5f,1};hint.preferred=1;
            require(chooseListening(emitter,90,body,dual,now(),&hint).index==2,"Zeus ignored clearer farther path");
            hint.updated=now()-2100;require(chooseListening(emitter,90,body,dual,now(),&hint).index==1,"Expired route hint remained active");
            dual.secondary.x=100;hint.updated=now();require(chooseListening(emitter,90,body,dual,now(),&hint).index==1,"Route hint bypassed authoritative range");
            dual.secondary.x=20;dual.secondary.cabin=2;dual.secondary.exposed=false;dual.secondary.vehicle="sealed";
            require(chooseListening(emitter,90,body,dual,now(),&hint).index==1,"Route hint bypassed sealed vehicle policy");
            std::cout<<"PASS: obstruction-aware Zeus paths.\n";
        }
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
        {
            RadioFilter hiss;std::array<float,samples*2> output{};
            hiss.mix(silentFrame,1,output,true,1,1);
            double energy=0;for(int i=0;i<samples;i++){energy+=output[i*2]*output[i*2];require(output[i*2+1]==0,"Radio hiss ignored ear routing");}
            require(energy>0,"Enabled radio background hiss was silent");
            output.fill(0);hiss.mix(silentFrame,0,output,true,0,1);
            require(std::all_of(output.begin(),output.end(),[](float v){return v==0;}),"Radio hiss ignored volume mute");
            for(int n=0;n<10;n++){output.fill(0);hiss.mix(silentFrame,1,output,true,0,0);}
            require(std::all_of(output.begin(),output.end(),[](float v){return v==0;}),"Disabling hiss did not restore silence");
            Client offline;require(offline.radioStatus()=="DISCONNECTED","Offline radio reports ready");
            bool rejected=false;try{offline.setRadioHiss(2);}catch(...){rejected=true;}require(rejected,"Invalid hiss gain accepted");
            require(!audio_host::separateProcess(GetCurrentProcessId()),"Capture allowed its own playback process");
        }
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
        {
            RadioState sr,lr;sr.active=lr.active=true;sr.updated=lr.updated=100;
            RadioScanner scanner;scanner.configure({{1200,-1,0},{400,1234,1}},100);
            require(scanner.receive(1200,-1,sr,lr,101),"Scanner failed first primary");
            require(!scanner.receive(400,1234,sr,lr,102),"Scanner mixed two frequencies");
            scanner.active(103);
            require(!scanner.receive(1200,-1,sr,lr,104),"Active receiver did not preempt scanner");
            require(scanner.receive(400,1234,sr,lr,804),"Scanner did not resume after quiet interval");
            require(!scanner.contains(400,-1,sr,lr,805),"Scanner bypassed encryption");
            require(!scanner.contains(1201,-1,sr,lr,805),"Scanner received unmonitored additional frequency");
            lr.active=false;require(!scanner.contains(400,1234,sr,lr,805),"Scanner used an unequipped LR");
            require(!scanner.contains(1200,-1,sr,lr,1700),"Expired scanner remained active");
            scanner.configure({},806);require(!scanner.contains(1200,-1,sr,lr,807),"Disabled scanner remained active");
        }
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
        one.active=two.active=false;relay.update(10,one);relay.update(20,two);
        // All four active receivers coexist; scanner is one extra receive-only stream.
        {
            Key sourceKey(unhex(relay.grant(300))),listenerKey(unhex(relay.grant(301)));
            SOCKET sourceSocket=socketAt(0),listenerSocket=socketAt(0);
            Header hi;hi.sequence=1;hi.id=300;send(sourceSocket,endpoint,sourceKey.seal(hi,Frame{}));hi.id=301;send(listenerSocket,endpoint,listenerKey.seal(hi,Frame{}));
            require(waitPacket(sourceSocket,sourceKey,2,500)&&waitPacket(listenerSocket,listenerKey,2,500),"Scanner handshake failed");
            State sourceState;sourceState.active=true;State listenerState=sourceState;listenerState.x=10;
            RadioState sr,lr;sr.active=lr.active=true;sr.primary=1200;sr.additional=1201;lr.primary=400;lr.additional=401;
            auto refresh=[&]{sourceState.updated=listenerState.updated=sr.updated=lr.updated=now();relay.update(300,sourceState);relay.update(301,listenerState);relay.updateRadio(300,sr);relay.updateRadio(300,lr,1);relay.updateRadio(301,sr);relay.updateRadio(301,lr,1);relay.scan(301,{{1300,-1,0},{1400,-1,0}});};
            refresh();Header tx;tx.id=300;tx.sequence=1;Frame speech;speech.pcm.fill(3000);
            for(auto type:{4u,5u,7u,8u}){tx.type=type;++tx.sequence;send(sourceSocket,endpoint,sourceKey.seal(tx,speech));}
            std::set<int> slots;auto end=now()+500;
            while(now()<end&&slots.size()<4){Bytes bytes;sockaddr_in from{};Header got;Frame receivedSlot;if(receive(listenerSocket,bytes,from)&&listenerKey.open(bytes,got,receivedSlot)&&got.type==4)slots.insert(receivedSlot.radioIndex*2+receivedSlot.slot);std::this_thread::sleep_for(std::chrono::milliseconds(2));}
            require(slots==std::set<int>({1,2,3,4}),"Active SR PRI/ADD and LR PRI/ADD did not coexist");
            RadioState scanTx=sr;scanTx.primary=1300;scanTx.updated=now();relay.updateRadio(300,scanTx);
            tx.type=4;++tx.sequence;send(sourceSocket,endpoint,sourceKey.seal(tx,speech));
            require(!waitPacket(listenerSocket,listenerKey,4,100),"Scanner ignored active-frequency priority");
            std::this_thread::sleep_for(std::chrono::milliseconds(650));refresh();scanTx.updated=now();relay.updateRadio(300,scanTx);
            ++tx.sequence;send(sourceSocket,endpoint,sourceKey.seal(tx,speech));
            require(waitPacket(listenerSocket,listenerKey,4,300),"Scanner failed to resume monitored primary");
            scanTx.primary=1400;scanTx.updated=now();relay.updateRadio(300,scanTx);++tx.sequence;send(sourceSocket,endpoint,sourceKey.seal(tx,speech));
            require(!waitPacket(listenerSocket,listenerKey,4,100),"Scanner played a second monitored frequency during hold");
            refresh();++tx.sequence;send(sourceSocket,endpoint,sourceKey.seal(tx,speech));
            require(waitPacket(listenerSocket,listenerKey,4,300),"Active PRI did not interrupt scanner");
            relay.revoke(300);relay.revoke(301);closesocket(sourceSocket);closesocket(listenerSocket);
            std::cout<<"PASS: four active SR/LR slots, single scanned primary, preemption and quiet-period resumption over authenticated UDP.\n";
        }
        // Authenticated observer routing, separate body position and receiver-specific radio copies.
        {
            Key talkKey(unhex(relay.grant(140))),watchKey(unhex(relay.grant(141))),targetKey(unhex(relay.grant(142)));
            SOCKET talk=socketAt(0),watch=socketAt(0),target=socketAt(0);
            Header hi;hi.sequence=1;hi.id=140;send(talk,endpoint,talkKey.seal(hi,Frame{}));hi.id=141;send(watch,endpoint,watchKey.seal(hi,Frame{}));hi.id=142;send(target,endpoint,targetKey.seal(hi,Frame{}));
            require(waitPacket(talk,talkKey,2,500)&&waitPacket(watch,watchKey,2,500)&&waitPacket(target,targetKey,2,500),"Zeus handshake failed");
            State speaker;speaker.active=true;speaker.range=20;State body=speaker;body.x=1000;State watched=speaker;watched.x=10;
            ZeusListening z;z.mode=1;z.camera.x=3;
            RadioState tx;tx.active=true;tx.primary=1000;tx.volume=1;RadioState rx=tx;
            auto sync=[&]{speaker.updated=body.updated=watched.updated=tx.updated=rx.updated=z.updated=now();relay.update(140,speaker);relay.update(141,body);relay.update(142,watched);relay.updateRadio(140,tx);relay.updateRadio(142,rx);relay.zeus(141,z);};
            Header packet;packet.id=140;packet.sequence=1;Frame pcm;pcm.pcm.fill(2000);
            auto transmit=[&](uint32_t type){sync();packet.type=type;packet.sequence++;pcm.audioSequence=packet.sequence;send(talk,endpoint,talkKey.seal(packet,pcm));};
            transmit(1);require(waitPacket(watch,watchKey,1,500),"Camera did not hear nearby voice while body distant");
            z.camera.x=2000;transmit(1);require(!waitPacket(watch,watchKey,1,60),"Camera-only heard outside camera range");
            z.mode=2;z.secondary=speaker;z.hasSecondary=true;transmit(1);require(waitPacket(watch,watchKey,1,500),"Second listening point failed");
            z.mode=2;z.camera.x=5;z.secondary.x=12;sync();waitPacket(watch,watchKey,99,20);
            Header hintPacket;hintPacket.id=141;hintPacket.type=13;hintPacket.sequence=2;Frame hintData;hintData.emitter=140;hintData.x=3;hintData.y=.5f;hintData.z=0;hintData.range=1;hintData.slot=1;
            send(watch,endpoint,watchKey.seal(hintPacket,hintData));std::this_thread::sleep_for(std::chrono::milliseconds(15));transmit(1);
            bool clearer=false;auto hintDeadline=now()+500;while(now()<hintDeadline){Bytes bytes;sockaddr_in from{};Header got;Frame observed;if(receive(watch,bytes,from)&&watchKey.open(bytes,got,observed)&&got.type==1){clearer=observed.slot==2;break;}std::this_thread::sleep_for(std::chrono::milliseconds(1));}
            require(clearer,"Authenticated obstruction feedback did not select clearer listener");
            z.mode=3;z.monitorPeer=142;transmit(4);require(waitPacket(watch,watchKey,12,500),"Selected receiver radio monitoring failed");
            // Own and selected reception of the same radio frame must not double-play.
            tx.updated=now();relay.updateRadio(141,tx);transmit(4);
            int copies=0;auto until=now()+80;while(now()<until){Bytes bytes;sockaddr_in from{};Header got;Frame observed;if(receive(watch,bytes,from)&&watchKey.open(bytes,got,observed)&&(got.type==4||got.type==12))copies++;std::this_thread::sleep_for(std::chrono::milliseconds(1));}
            require(copies==1,"Own and monitored radio duplicated a frame");
            RadioState off;off.updated=now();relay.updateRadio(141,off);
            State vehicle=watched;vehicle.vehicle="zeus-vehicle";vehicle.cabin=2;vehicle.exposed=false;vehicle.updated=now();rx.updated=now();relay.vehicleRadio(1000142,vehicle,rx);
            z.monitorPeer=0;z.monitorVehicle="zeus-vehicle";transmit(4);require(waitPacket(watch,watchKey,12,500),"Selected vehicle radio monitoring failed");
            relay.revoke(1000142);z.monitorPeer=142;z.monitorVehicle="-";
            rx.primaryCode=42;transmit(4);require(!waitPacket(watch,watchKey,12,60),"Monitoring bypassed selected receiver code");
            rx.primaryCode=-1;rx.volume=0;transmit(4);require(!waitPacket(watch,watchKey,12,60),"Muted selected receiver leaked monitoring audio");
            rx.volume=1;z.mode=1;transmit(4);require(!waitPacket(watch,watchKey,12,60),"Camera-only mode received selected radio");
            z.mode=3;z.monitorPeer=142;sync();z.updated=now()-1100;relay.zeus(141,z);packet.type=4;packet.sequence++;pcm.audioSequence=packet.sequence;send(talk,endpoint,talkKey.seal(packet,pcm));require(!waitPacket(watch,watchKey,12,60),"Expired observer retained radio monitoring");
            // An observer speaking must still originate at their body, not their camera.
            z.mode=1;z.camera.x=3;sync();Header own;own.id=141;own.type=1;own.sequence=3;send(watch,endpoint,watchKey.seal(own,pcm));
            require(!waitPacket(talk,talkKey,1,60),"Observer transmission moved to camera");
            relay.revoke(140);relay.revoke(141);relay.revoke(142);closesocket(talk);closesocket(watch);closesocket(target);
            std::cout<<"PASS: Zeus authenticated camera/secondary routing, body transmission, selected radio code/mute checks and stale access cleanup.\n";
        }
        one.active=two.active=true;one.updated=two.updated=now();relay.update(10,one);relay.update(20,two);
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
        nativeClient.start("localhost",port,30,clientSecret,false);
        State listenerState;listenerState.active=true;listenerState.x=6;listenerState.updated=now();
        nativeClient.update(listenerState);relay.update(30,listenerState);
        auto deadline=now()+1000;while(!nativeClient.connected()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.connected(),"Native client handshake failed");
        two.updated=now();relay.update(20,two);
        voice.id=20;voice.sequence=2;send(b,endpoint,second.seal(voice,speech));
        deadline=now()+500;while(!nativeClient.rx()&&now()<deadline)std::this_thread::sleep_for(std::chrono::milliseconds(2));
        require(nativeClient.rx()==1,"Native client receive failed");
        require(nativeClient.sourceList().find("[\"20\",5,0,0,false,\"20\",0]")!=std::string::npos,"Authenticated source was not exposed for geometry checks");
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
        relay.jammingPolicy(0,1);Jammer liveJam;liveJam.x=4000;liveJam.range=500;liveJam.warmup=1;liveJam.updated=now();relay.jammer(1,liveJam);
        sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,80),"Live jammer failed to block authenticated radio");
        liveJam.high=999;liveJam.updated=now();relay.jammer(1,liveJam);
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Band selection blocked unrelated channel");
        liveJam.high=5120;liveJam.warmup=0;relay.jammer(1,liveJam);
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Stopping jammer did not restore radio");
        relay.jammingPolicy(1,1);liveJam.warmup=1;liveJam.updated=now();relay.jammer(1,liveJam);
        require(relay.requestedJammingPaths().find("\"61\"")!=std::string::npos,"Receiver shielding was not requested");
        JammingPath shield;shield.from={liveJam.x,liveJam.y,liveJam.z};shield.to={radioPositionB.x,radioPositionB.y,radioPositionB.z};shield.low=shield.high=1000;shield.updated=now();
        relay.jammingPath(1,61,shield);
        sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Terrain shielding failed to protect receiver");
        require(relay.requestedJammingPaths().find("\"61\"")==std::string::npos,"Fresh shielding cache repeated probes");
        relay.jammingPolicy(0,1);require(relay.requestedJammingPaths()=="[]","Arcade requested terrain probes");
        relay.jammingPolicy(1,1);sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,80),"Unshielded realism receiver escaped jammer");
        relay.jammingPolicy(1,0);sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Zero strength did not bypass jamming");
        relay.jammingPolicy(0,1);liveJam.warmup=0;relay.jammer(1,liveJam);
        rxRadio.primaryCode=42;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Code protection was bypassed");
        txRadio.additionalCode=42;sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Matching protected channel failed");
        radioPositionA.radioTransmit=false;sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Medic call window allowed radio transmission");
        radioPositionA.radioTransmit=true;
        relay.model(1,5000);sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Missing terrain path bypassed enforcement");
        require(relay.requestedPaths().find("\"60\",\"61\"")!=std::string::npos,"Terrain path was not requested");
        relay.path(60,61,2000);sendRadio(5);require(!waitPacket(radioSocketB,radioReceiver,4,60),"Blocked radio path leaked audio");
        relay.model(1,5000,"clear");relay.path(60,61,0);sendRadio(5);require(waitPacket(radioSocketB,radioReceiver,4,500),"Clear terrain path failed");
        // One measured geometry supports immediate retuning without stale frequency-specific loss.
        const int savedTx=txRadio.additional,savedRx=rxRadio.primary;
        relay.model(1,5000,"spectrum");relay.path(60,61,0,2000);
        txRadio.additional=rxRadio.primary=300;sendRadio(5);
        require(waitPacket(radioSocketB,radioReceiver,4,500),"Low-frequency profile did not pass");
        txRadio.additional=rxRadio.primary=5120;sendRadio(5);
        require(!waitPacket(radioSocketB,radioReceiver,4,80),"Retuning reused low-frequency penalty");
        relay.model(0,5000);sendRadio(5);
        require(waitPacket(radioSocketB,radioReceiver,4,500),"Arcade did not bypass frequency penalty");
        txRadio.additional=savedTx;rxRadio.primary=savedRx;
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
            require(nativeClient.rx()>0&&nativeClient.sourceList().find(",false,\"71\",0]")!=std::string::npos,"Speaker source did not reach client geometry path at the receiver position");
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
            passenger.intercomGroup=1;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(!waitPacket(sb,kb,10,100),"Crew traffic leaked into passenger network over UDP");
            driver.intercomAll=true;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(waitPacket(sb,kb,10,500),"All-call failed over UDP");
            require(!waitPacket(sb,kb,10,80),"All-call duplicated delivery");
            passenger.intercomConnected=false;sync();cabinHeader.sequence++;send(sa,endpoint,ka.seal(cabinHeader,speech));
            require(!waitPacket(sb,kb,10,100),"Disconnected headset received UDP intercom");
            passenger.intercomConnected=true;passenger.intercomGroup=0;driver.intercomAll=false;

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
            relay.jammingPolicy(1,1);relay.jammingPolicy(0,1);Jammer towerJam;towerJam.x=4000;towerJam.range=500;towerJam.warmup=1;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Clean relay regenerated fully jammed tower hop");
            State alternate=t1;alternate.x=4000;alternate.y=1000;alternate.updated=now();relay.tower(10000004,alternate);
            relay.path(111,10000004,0);relay.path(10000004,10000002,0);
            syncTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Unjammed alternate tower route was blocked");
            alternate.active=false;relay.tower(10000004,alternate);
            towerJam.high=999;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(waitPacket(bb,bk,4,500),"Tower route cache ignored jammer frequency band");
            relay.jammingPolicy(1,1);relay.jammingPolicy(0,1);towerJam.high=5120;towerJam.x=8500;towerJam.updated=now();relay.jammer(8,towerJam);
            syncTowers();sendTowerA();require(!waitPacket(bb,bk,4,80),"Tower listener leg bypassed jammer");
            relay.jammingPolicy(1,1);relay.jammingPolicy(0,1);towerJam.x=4000;towerJam.updated=now();relay.jammer(8,towerJam);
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
        // Physical radio lifecycle and handset arbitration over authenticated UDP.
        relay.model(0,5000);relay.towerPolicy(false,true,2000);
        for(int band=0;band<2;band++){
            constexpr uint32_t stationId=6000001;
            Key remoteKey(unhex(relay.grant(310))),ownerKey(unhex(relay.grant(311))),handKey(unhex(relay.grant(312)));
            SOCKET remoteSocket=socketAt(0),ownerSocket=socketAt(0),handSocket=socketAt(0);
            Header hi;hi.sequence=1;
            for(auto pair:{std::pair<uint32_t,SOCKET>{310,remoteSocket},{311,ownerSocket},{312,handSocket}}){hi.id=pair.first;auto& handshakeKey=pair.first==310?remoteKey:(pair.first==311?ownerKey:handKey);send(pair.second,endpoint,handshakeKey.seal(hi,Frame{}));require(waitPacket(pair.second,handshakeKey,2,500),"Field radio handshake failed");}
            State station;station.active=true;State owner=station,hand=station,remote=station;hand.x=2;remote.x=100;
            RadioState tuning;tuning.active=true;tuning.primary=band?300:1200;tuning.additional=tuning.primary+1;
            RadioState remoteTuning=tuning;uint64_t remoteSeq=1,ownerSeq=1,handSeq=1;
            bool speaker=true;
            auto refreshField=[&]{station.updated=owner.updated=hand.updated=remote.updated=tuning.updated=remoteTuning.updated=now();relay.update(310,remote);relay.update(311,owner);relay.update(312,hand);relay.updateRadio(310,remoteTuning,band);relay.updateRadio(311,tuning,band);relay.updateRadio(312,tuning,band);relay.fieldRadio(stationId,station,tuning,speaker);relay.fieldBind(311,band?0:stationId,band?stationId:0,0);relay.fieldBind(312,0,0,stationId);relay.scan(stationId,{{tuning.primary+10,-1,band},{tuning.primary+20,-1,band}});};
            auto packet=[&](SOCKET socket,Key& key,uint32_t id,uint64_t& seq){Header tx;tx.id=id;tx.sequence=++seq;tx.type=band?7:4;Frame pcm;pcm.pcm.fill(3000);pcm.audioSequence=seq;pcm.x=9999;send(socket,endpoint,key.seal(tx,pcm));};
            auto body=[&](SOCKET socket,Key& key,uint32_t type,int timeout){auto end=now()+timeout;while(now()<end){Bytes bytes;sockaddr_in from{};Header got;Frame frame;if(receive(socket,bytes,from)&&key.open(bytes,got,frame)&&got.type==type)return std::optional<Frame>(frame);std::this_thread::sleep_for(std::chrono::milliseconds(2));}return std::optional<Frame>{};};
            // Actual game frames contain the authenticated source position; packet deliberately uses 9999 for handset origin tests only.
            auto remotePacket=[&]{Header tx;tx.id=310;tx.sequence=++remoteSeq;tx.type=band?7:4;Frame pcm;pcm.pcm.fill(3000);pcm.audioSequence=remoteSeq;pcm.x=100;send(remoteSocket,endpoint,remoteKey.seal(tx,pcm));};
            // A carried radio must be audible to its transmitter through a DIFFERENT placed speaker.
            remote.x=3;refreshField();relay.fieldRadio(6000002,remote,remoteTuning,false);
            relay.fieldBind(310,band?0:6000002,band?6000002:0,0);
            relay.model(1,5000,"placed speaker self-listen");remotePacket();
            std::this_thread::sleep_for(std::chrono::milliseconds(40));
            require(relay.requestedPaths().find("\"6000002\",\"6000001\"")!=std::string::npos,"Physical transmitter-to-station propagation not requested");
            relay.path(6000002,stationId,0);remotePacket();
            auto ownSpeaker=body(remoteSocket,remoteKey,9,300);
            require(ownSpeaker&&ownSpeaker->emitter==stationId&&ownSpeaker->channel==tuning.primary,"Separate placed speaker suppressed original talker");
            relay.fieldBind(310,0,0,0);relay.revoke(6000002);relay.model(0,5000);remote.x=100;
            body(ownerSocket,ownerKey,99,20);body(handSocket,handKey,99,20);
            tuning.speaker=true;refreshField();remotePacket();
            require(body(ownerSocket,ownerKey,9,300).has_value(),"Physical speaker was not audible to owner");
            auto heard=body(handSocket,handKey,4,300);require(heard&&heard->radioIndex==band&&heard->channel==tuning.primary,"Handset did not receive configured primary");
            require(!body(handSocket,handKey,9,50),"Handset heard duplicate speaker copy");
            require(!body(ownerSocket,ownerKey,9,50),"Owner heard duplicate carried and physical speaker copies");
            remoteTuning.primary=tuning.additional;refreshField();remotePacket();heard=body(handSocket,handKey,4,300);require(heard&&heard->slot==2,"Handset did not receive ADD");
            owner.active=false;refreshField();remotePacket();require(body(handSocket,handKey,4,300).has_value(),"Radio stopped receiving after carrier death");
            std::this_thread::sleep_for(std::chrono::milliseconds(720));remoteTuning.primary=tuning.primary+10;refreshField();remotePacket();heard=body(handSocket,handKey,4,300);require(heard&&heard->radioIndex==2,"Physical radio primary scanning failed");
            remoteTuning.primary=tuning.primary+20;refreshField();remotePacket();require(!body(handSocket,handKey,4,70),"Physical scanner received two monitored nets at once");
            remoteTuning.primary=tuning.primary;refreshField();remotePacket();heard=body(handSocket,handKey,4,300);require(heard&&heard->radioIndex==band,"Default tuning did not preempt physical scanner");
            // Shared transmitter uses the station position and server tuning, not submitted client frame position.
            owner.active=true;tuning.speaker=false;speaker=false;refreshField();packet(handSocket,handKey,312,handSeq);
            heard=body(remoteSocket,remoteKey,4,300);require(heard&&heard->x==0&&heard->channel==tuning.primary,"Handset transmission used body/spoofed position or tuning");
            packet(ownerSocket,ownerKey,311,ownerSeq);require(!body(remoteSocket,remoteKey,4,70),"Two people transmitted on one physical set");
            std::this_thread::sleep_for(std::chrono::milliseconds(260));refreshField();packet(ownerSocket,ownerKey,311,ownerSeq);require(body(remoteSocket,remoteKey,4,300).has_value(),"Owner did not regain transmitter after handset released PTT");
            hand.x=7;refreshField();packet(handSocket,handKey,312,handSeq);require(!body(remoteSocket,remoteKey,4,70),"Out-of-range handset transmitted");
            relay.revoke(stationId);packet(handSocket,handKey,312,handSeq);require(!body(remoteSocket,remoteKey,4,70),"Deleted physical radio still transmitted");
            relay.revoke(310);relay.revoke(311);relay.revoke(312);closesocket(remoteSocket);closesocket(ownerSocket);closesocket(handSocket);
        }
        std::cout<<"PASS: SR/LR physical speakers, shared handset PRI/ADD, death persistence, scan preemption, single transmitter, origin enforcement, range and deletion.\n";
        closesocket(a);closesocket(b);relay.stop();
        std::cout<<"PASS: receiver jamming, shielding cache, Realism/Arcade, warmup, band presets, smoothing, authenticated direct blocking and tower uplink/hop/downlink blocking; directed multi-hop tower relay, one-way reach, cycle deduplication, terrain loss, destroyed towers, tower hop limits, full-strength radius, fixed listener fade, occlusion cache refresh, code matching, server toggle, independent modes, clean regeneration and live zero/half/double/quadruple range; unoccupied vehicle speaker reception, ten-metre cap, code matching, shutdown, AI activity, no mounted self-echo; vehicle cabin policy, authenticated intercom routing, turned-out exception, aircraft isolation, intercom DSP; obstruction frequency filtering, reduced ranges, clear-path fidelity, smooth transitions, geometry handoff and cleanup; waveform-preserving batched capture, jittered replay clock, crypto authentication, stereo direction, range, UDP relay, replay rejection, inactive listener, revocation, native client handshake/receive/stop, private diagnostic capture and encrypted playback, fixed source, diagnostic range and stop, live device selection and failure without reconnect. No microphone opened.\n";
        return 0;
    }catch(const std::exception& ex){std::cerr<<"FAIL: "<<ex.what()<<'\n';return 1;}
}
