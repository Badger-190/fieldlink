// Original local-only playback bridge. No network ports or desktop capture.
namespace audio_host {
constexpr LONG version=1,slotCount=8,blocks=32,blockSamples=1920;
struct Slot {
    volatile LONG state=0; // 0 free, 1 filling, 2 requested, 3 ready, 4 close, -1 failed
    DWORD owner=0;int rate=0;char device[160]{};
    volatile LONG written=0,read=0,queued=0;
    int16_t pcm[blocks][blockSamples]{};
};
struct Shared {LONG protocol=0;DWORD host=0;volatile LONG heartbeat=0;Slot slots[slotCount];};
inline std::wstring name(){DWORD session=0;ProcessIdToSessionId(GetCurrentProcessId(),&session);return L"Local\\FieldlinkAudioHost_v1_"+std::to_wstring(session);}
inline bool separateProcess(DWORD host){
    HANDLE snapshot=CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS,0);if(snapshot==INVALID_HANDLE_VALUE)return false;
    std::map<DWORD,DWORD> parents;PROCESSENTRY32W p{};p.dwSize=sizeof(p);
    if(Process32FirstW(snapshot,&p))do {parents[p.th32ProcessID]=p.th32ParentProcessID;}while(Process32NextW(snapshot,&p));
    CloseHandle(snapshot);std::set<DWORD> seen;
    while(host&&seen.insert(host).second){if(host==GetCurrentProcessId())return false;auto it=parents.find(host);if(it==parents.end())break;host=it->second;}
    return true;
}
inline std::atomic<int> localStreams{0},remoteStreams{0};
inline void launch(){
    // Ask the user's desktop shell to launch our bundled helper. A direct child
    // would be included in Windows process-tree capture and cause feedback.
    static std::mutex launchMutex;std::lock_guard lock(launchMutex);
    HANDLE existing=OpenFileMappingW(FILE_MAP_READ,FALSE,name().c_str());if(existing){CloseHandle(existing);return;}
    HMODULE module=nullptr;
    if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,reinterpret_cast<LPCWSTR>(&launch),&module))return;
    wchar_t path[32768]{};if(!GetModuleFileNameW(module,path,32768))return;
    auto helper=std::filesystem::path(path).parent_path()/L"FieldlinkAudioHost.exe";
    if(!std::filesystem::is_regular_file(helper))return;
    Microsoft::WRL::ComPtr<IShellWindows> windows;
    if(FAILED(CoCreateInstance(CLSID_ShellWindows,nullptr,CLSCTX_LOCAL_SERVER,IID_PPV_ARGS(&windows))))return;
    VARIANT empty{};VariantInit(&empty);long hwnd=0;
    Microsoft::WRL::ComPtr<IDispatch> desktop;
    if(FAILED(windows->FindWindowSW(&empty,&empty,SWC_DESKTOP,&hwnd,SWFO_NEEDDISPATCH,&desktop))||!desktop)return;
    Microsoft::WRL::ComPtr<IServiceProvider> services;if(FAILED(desktop.As(&services)))return;
    Microsoft::WRL::ComPtr<IShellBrowser> browser;if(FAILED(services->QueryService(SID_STopLevelBrowser,IID_PPV_ARGS(&browser))))return;
    Microsoft::WRL::ComPtr<IShellView> view;if(FAILED(browser->QueryActiveShellView(&view)))return;
    Microsoft::WRL::ComPtr<IDispatch> background;if(FAILED(view->GetItemObject(SVGIO_BACKGROUND,IID_PPV_ARGS(&background))))return;
    Microsoft::WRL::ComPtr<IShellFolderViewDual> folder;if(FAILED(background.As(&folder)))return;
    Microsoft::WRL::ComPtr<IDispatch> application;if(FAILED(folder->get_Application(&application)))return;
    Microsoft::WRL::ComPtr<IShellDispatch2> shell;if(FAILED(application.As(&shell)))return;
    BSTR file=SysAllocString(helper.c_str());if(!file)return;
    VARIANT hidden{};hidden.vt=VT_I4;hidden.lVal=SW_HIDE;
    HRESULT result=shell->ShellExecute(file,empty,empty,empty,hidden);SysFreeString(file);if(FAILED(result))return;
    auto start=GetTickCount();while(GetTickCount()-start<2000){
        HANDLE ready=OpenFileMappingW(FILE_MAP_READ,FALSE,name().c_str());if(ready){CloseHandle(ready);Sleep(20);return;}Sleep(10);
    }
}
class Bridge {
    HANDLE mapping=nullptr;Shared* shared=nullptr;Slot* slot=nullptr;int count=0;bool counted=false;
public:
    ~Bridge(){close();}
    bool open(const std::string& device,int rate){
        close();launch();mapping=OpenFileMappingW(FILE_MAP_ALL_ACCESS,FALSE,name().c_str());if(!mapping)return false;
        shared=static_cast<Shared*>(MapViewOfFile(mapping,FILE_MAP_ALL_ACCESS,0,0,sizeof(Shared)));
        if(!shared||shared->protocol!=version||!separateProcess(shared->host)||DWORD(GetTickCount()-DWORD(shared->heartbeat))>2000){close();return false;}
        if(device.size()>=160||(rate!=16000&&rate!=48000)){close();return false;}
        for(auto& s:shared->slots)if(InterlockedCompareExchange(&s.state,1,0)==0){slot=&s;break;}
        if(!slot){close();return false;}
        slot->owner=GetCurrentProcessId();slot->rate=rate;count=rate/50*2;
        std::copy(device.begin(),device.end(),slot->device);slot->device[device.size()]=0;
        slot->written=slot->read=slot->queued=0;InterlockedExchange(&slot->state,2);
        auto start=GetTickCount();while(slot->state==2&&GetTickCount()-start<1500)Sleep(2);
        if(slot->state!=3){close();return false;}
        ++remoteStreams;counted=true;return true;
    }
    void close(){if(counted){--remoteStreams;counted=false;}if(slot){InterlockedExchange(&slot->state,4);slot=nullptr;}if(shared)UnmapViewOfFile(shared);shared=nullptr;if(mapping)CloseHandle(mapping);mapping=nullptr;}
    bool active()const{return slot!=nullptr;}
    void check()const{if(!slot||slot->state!=3||DWORD(GetTickCount()-DWORD(shared->heartbeat))>2000)throw std::runtime_error("Fieldlink Audio Host stopped; restart audio or choose a device again");}
    size_t queued()const{check();return size_t(slot->written-slot->read)+size_t(std::max(0L,LONG(slot->queued)));}
    template<size_t N> void append(const std::array<int16_t,N>& data){
        check();if(N!=size_t(count))throw std::runtime_error("Audio host frame size mismatch");
        LONG w=slot->written;if(w-slot->read>=blocks)throw std::runtime_error("Audio host queue overflow");
        std::copy(data.begin(),data.end(),slot->pcm[w%blocks]);InterlockedIncrement(&slot->written);
    }
};
}
