// Synthetic server station integration. No microphone or playback device is opened.
static void testBroadcast(const std::string& folder){
 using namespace fieldlink;
 // Deterministic pacing: irregular wakeups must not accumulate into sender drift.
 uint64_t clock=1000,frames=0,t=1000;
 require(!musicFrameDue(1019,clock),"Broadcast frame emitted early");
 require(musicFrameDue(1023,clock)&&clock==1020,"Small wakeup delay shifted the deadline");
 clock=1000;
 for(unsigned i=0;t<61000;++i){t=std::min<uint64_t>(61000,t+((i%7)==0?5:2));if(musicFrameDue(t,clock))++frames;}
 require(frames==3000&&clock==61000,"Broadcast pacing drifted during irregular wakeups");
 require(musicFrameDue(61200,clock)&&clock==61200,"Long stall did not reset sender clock");
 require(!musicFrameDue(61202,clock),"Long stall caused an unbounded catch-up burst");
 Relay voice,music(true);uint16_t port=0,voicePort=0;
 for(int i=0;i<30;i++){try{port=uint16_t(26000+GetCurrentProcessId()%10000+i*2);music.start(port);voicePort=port+1;voice.start(voicePort);break;}catch(...){music.stop();port=0;}}
 require(port!=0,"Station test ports unavailable");
 StationService stations(voice,music);
 auto cmd=[&](const std::string& verb,const std::string& args=""){std::istringstream in(args);return stations.command(verb,in);};
 cmd("folder",folder);for(int i=0;i<500&&cmd("count")=="0";i++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
 require(std::stoi(cmd("count"))>0,"Server catalog did not load");require(cmd("list","0").find(folder)==std::string::npos,"Catalog exposed local server paths");
 auto indices=cmd("indices","0");int index=std::stoi(indices.substr(1));
 bool rejected=false;try{cmd("select","9 0 1");}catch(...){rejected=true;}require(rejected,"Unbounded station ID accepted");
 rejected=false;try{cmd("select","1 65535 1");}catch(...){rejected=true;}require(rejected,"Unknown catalog track accepted");
 Key key(unhex(music.grant(77)));SOCKET rx=socketAt(0);sockaddr_in endpoint{};endpoint.sin_family=AF_INET;endpoint.sin_port=htons(port);inet_pton(AF_INET,"127.0.0.1",&endpoint.sin_addr);
 Key micKey(unhex(voice.grant(78)));SOCKET tx=socketAt(0);auto voiceEndpoint=endpoint;voiceEndpoint.sin_port=htons(voicePort);
 Header hello;hello.id=77;hello.sequence=1;send(rx,endpoint,key.seal(hello,Frame{}));hello.id=78;send(tx,voiceEndpoint,micKey.seal(hello,Frame{}));
 State listener;listener.active=true;listener.updated=now();listener.x=5;
 State presenter=listener;State emitter=listener;emitter.x=0;uint64_t seq=1,musicSequence=1,lastHello=0;
 auto refresh=[&](bool enabled=true,bool playing=true){if(now()-lastHello>250){Header h;h.id=77;h.sequence=++musicSequence;send(rx,endpoint,key.seal(h,Frame{}));lastHello=now();}listener.updated=presenter.updated=now();music.update(77,listener);voice.update(78,presenter);music.musicGrant(1,UINT32_MAX,emitter,.5f,0);music.stationTune(1,1,1);cmd("gate",std::string("1 ")+(enabled?"1 ":"0 ")+(playing?"1":"0"));};
 auto receiveMusic=[&](int ms,bool refreshState=true){auto end=now()+ms;int count=0;while(now()<end){if(refreshState)refresh();Bytes wire;sockaddr_in from{};Header h;Frame frame;if(receive(rx,wire,from)&&key.open(wire,h,frame)&&h.type==11){require(frame.emitter==1&&frame.range==50,"Station bypassed speaker metadata");++count;}std::this_thread::sleep_for(std::chrono::milliseconds(5));}return count;};
 cmd("select","1 "+std::to_string(index)+" 1");refresh();require(receiveMusic(700)>5,"Server-owned station failed to stream");
 // No operator or player-owned source is needed to continue streaming.
 voice.revoke(78);require(receiveMusic(400)>5,"Station stopped when presenter disconnected");
 cmd("gate","1 1 0");receiveMusic(80,false);require(receiveMusic(160,false)==0,"Paused station kept streaming music");
 refresh(false,false);require(receiveMusic(100,false)==0,"Disabled transmitter emitted audio");
 refresh();require(receiveMusic(300)>3,"Station failed to resume");
 music.stationTune(1,2,1);cmd("gate","1 1 1");receiveMusic(60,false);require(receiveMusic(100,false)==0,"Wrong frequency received station audio");
 refresh();music.stationTune(1,1,0);receiveMusic(60,false);require(receiveMusic(100,false)==0,"Zero reception quality leaked music");
 // Live announcements use the voice microphone input, not music or game audio.
 Key newMic(unhex(voice.grant(78)));hello.id=78;hello.sequence=1;send(tx,voiceEndpoint,newMic.seal(hello,Frame{}));seq=1;
 refresh(true,false);Frame speech;speech.pcm.fill(3000);
 for(int i=0;i<3;i++){Header h;h.id=78;h.type=14;h.sequence=++seq;send(tx,voiceEndpoint,newMic.seal(h,speech));}
 std::this_thread::sleep_for(std::chrono::milliseconds(60));require(receiveMusic(80,false)==0,"Unauthorized station microphone was broadcast");
 int received=0;
 for(int i=0;i<25;i++){refresh(true,false);voice.stationMic(78,1);Header h;h.id=78;h.type=14;h.sequence=++seq;send(tx,voiceEndpoint,newMic.seal(h,speech));received+=receiveMusic(20,false);}
 require(received>5,"Authorized live announcements not heard without music");
 voice.stationMic(78,0);receiveMusic(100,false);for(int i=0;i<3;i++){Header h;h.id=78;h.type=14;h.sequence=++seq;send(tx,voiceEndpoint,newMic.seal(h,speech));}require(receiveMusic(100,false)==0,"Released presenter still transmitted");
 cmd("refresh");require(cmd("status","1").front()=='[',"Refresh invalidated current station");
 cmd("remove","1");receiveMusic(60,false);require(receiveMusic(100,false)==0,"Deleted station kept streaming");
 // Two server sources and a player's regular MusicClient run together on the same relay.
 MusicClient personal;personal.start("127.0.0.1",port,79,music.grant(79),false);
 auto personalCommand=[&](const std::string& verb,const std::string& args=""){std::istringstream in(args);return personal.musicCommand(verb,in);};
 personalCommand("folder",folder);
 for(int i=0;i<500&&personalCommand("count","-1")=="0";i++)std::this_thread::sleep_for(std::chrono::milliseconds(10));
 personalCommand("select","3 "+std::to_string(index)+" 1");personalCommand("gate","1");
 cmd("select","1 "+std::to_string(index)+" 2");cmd("select","2 "+std::to_string(index)+" 1");
 std::array<int,4> streams{};auto until=now()+2000;
 while(now()<until){
  refresh();cmd("gate","2 1 1");music.musicGrant(2,UINT32_MAX,emitter,.5f,0);music.stationTune(2,2,1);
  music.update(79,listener);personal.update(listener);music.musicGrant(3,79,emitter,.5f,0);
  for(int n=0;n<16;n++){Bytes wire;sockaddr_in from{};Header h;Frame f;if(!receive(rx,wire,from))break;if(key.open(wire,h,f)&&h.type==11&&f.emitter<streams.size())++streams[f.emitter];}
  std::this_thread::sleep_for(std::chrono::milliseconds(5));
 }
 require(streams[1]>50&&streams[2]>50&&streams[3]>50,"Server sources interrupted each other or regular player music");
 personal.stop();music.revoke(79);cmd("remove","2");cmd("remove","1");
 // Reusing a station ID must not deliver its previous source or hang during shutdown.
 for(int i=0;i<5;i++){cmd("select","1 "+std::to_string(index)+" "+std::to_string(10+i));cmd("gate","1 1 1");cmd("remove","1");}
 auto diagnostics=cmd("diagnostics");
 for(auto& ch:diagnostics)if(ch=='['||ch==']'||ch==',')ch=' ';
 std::istringstream stats(diagnostics);uint64_t ticks,resets,peak,emitted,empty,errors;
 require(bool(stats>>ticks>>resets>>peak>>emitted>>empty>>errors)&&ticks>0&&emitted>0&&errors==0,"Invalid broadcast sender diagnostics");
 stations.reset();closesocket(rx);closesocket(tx);music.stop();voice.stop();
 std::cout<<"PASS: shared MusicClient server/player sources, concurrent stations, remove/recreate shutdown, fixed-clock pacing, long-stall recovery, sender diagnostics, server catalog, bounded stations, server-only track selection, shared speaker routing, operator disconnect, pause/resume, disabled transmitter, wrong/zero reception, authorized announcements, release, refresh and deletion. No microphone or playback device opened.\n";
}
