// Automatically launched through the desktop shell, outside Arma's process tree.
#include "fieldlink.cc"
#include <iostream>
int main(){
    using namespace fieldlink;
    try {
        ComScope com;
        HANDLE mapping=CreateFileMappingW(INVALID_HANDLE_VALUE,nullptr,PAGE_READWRITE,0,sizeof(audio_host::Shared),audio_host::name().c_str());
        if(!mapping)throw std::runtime_error("Cannot create audio host bridge");
        if(GetLastError()==ERROR_ALREADY_EXISTS){CloseHandle(mapping);std::cout<<"Fieldlink Audio Host is already running.\n";return 0;}
        auto shared=static_cast<audio_host::Shared*>(MapViewOfFile(mapping,FILE_MAP_ALL_ACCESS,0,0,sizeof(audio_host::Shared)));
        if(!shared){CloseHandle(mapping);throw std::runtime_error("Cannot map audio host bridge");}
        shared->host=GetCurrentProcessId();shared->protocol=audio_host::version;
        std::array<LocalPlayback,audio_host::slotCount> playback;
        auto lastUsed=GetTickCount();
        while(true){
            shared->heartbeat=LONG(GetTickCount());
            for(int i=0;i<audio_host::slotCount;i++){
                auto& s=shared->slots[i];auto& out=playback[i];
                try {
                    if(s.state!=0&&s.owner){
                        HANDLE owner=OpenProcess(SYNCHRONIZE,FALSE,s.owner);
                        bool gone=!owner||WaitForSingleObject(owner,0)==WAIT_OBJECT_0;if(owner)CloseHandle(owner);
                        if(gone)InterlockedExchange(&s.state,4);else lastUsed=GetTickCount();
                    }
                    if(s.state==2){
                        if((s.rate!=16000&&s.rate!=48000)||s.device[159]!=0)throw std::runtime_error("Invalid stream request");
                        out.open(s.device,s.rate);InterlockedExchange(&s.state,3);
                    }
                    if(s.state==3){
                        HANDLE owner=OpenProcess(SYNCHRONIZE,FALSE,s.owner);
                        bool gone=!owner||WaitForSingleObject(owner,0)==WAIT_OBJECT_0;if(owner)CloseHandle(owner);
                        if(gone)InterlockedExchange(&s.state,4);
                        else {
                            while(s.read<s.written&&out.queued()<6){
                                LONG r=s.read;
                                if(s.written-r>audio_host::blocks)throw std::runtime_error("Invalid audio queue");
                                if(s.rate==16000){std::array<int16_t,640> data;std::copy_n(s.pcm[r%audio_host::blocks],640,data.begin());out.append(data);}
                                else {std::array<int16_t,1920> data;std::copy_n(s.pcm[r%audio_host::blocks],1920,data.begin());out.append(data);}
                                InterlockedIncrement(&s.read);
                            }
                            out.pump();InterlockedExchange(&s.queued,LONG(out.queued()));
                        }
                    }
                    if(s.state==4){out.close();InterlockedExchange(&s.state,0);}
                }catch(const std::exception& e){out.close();InterlockedExchange(&s.state,-1);std::cerr<<"Audio stream: "<<e.what()<<'\n';}
            }
            if(GetTickCount()-lastUsed>15000)break;
            Sleep(2);
        }
        for(auto& out:playback)out.close();UnmapViewOfFile(shared);CloseHandle(mapping);
        return 0;
    }catch(const std::exception& e){std::cerr<<e.what()<<'\n';return 1;}
}
