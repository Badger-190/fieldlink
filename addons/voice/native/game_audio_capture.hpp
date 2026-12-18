// Original process-only capture. Never falls back to whole-device loopback.
class CaptureActivation final : public Microsoft::WRL::RuntimeClass<Microsoft::WRL::RuntimeClassFlags<Microsoft::WRL::ClassicCom>,IActivateAudioInterfaceCompletionHandler,Microsoft::WRL::FtmBase> {
public:
    HANDLE done=CreateEventW(nullptr,TRUE,FALSE,nullptr);
    HRESULT result=E_PENDING;
    Microsoft::WRL::ComPtr<IAudioClient> client;
    ~CaptureActivation(){if(done)CloseHandle(done);}
    HRESULT STDMETHODCALLTYPE ActivateCompleted(IActivateAudioInterfaceAsyncOperation* operation) override {
        Microsoft::WRL::ComPtr<IUnknown> object;
        HRESULT activation=E_FAIL;result=operation->GetActivateResult(&activation,&object);
        if(SUCCEEDED(result))result=activation;
        if(SUCCEEDED(result))result=object.As(&client);
        SetEvent(done);return S_OK;
    }
};
class GameAudioCapture {
    Microsoft::WRL::ComPtr<IAudioClient> client;
    Microsoft::WRL::ComPtr<IAudioCaptureClient> capture;
    std::deque<int16_t> pending;
    RadioBand high{250,.707f,1},low{3800,.707f,0};
public:
    ~GameAudioCapture(){close();}
    void close(){if(client)client->Stop();capture.Reset();client.Reset();pending.clear();}
    bool active()const{return capture!=nullptr;}
    void open(){
        close();
        AUDIOCLIENT_ACTIVATION_PARAMS params{};params.ActivationType=AUDIOCLIENT_ACTIVATION_TYPE_PROCESS_LOOPBACK;
        params.ProcessLoopbackParams.TargetProcessId=GetCurrentProcessId();
        params.ProcessLoopbackParams.ProcessLoopbackMode=PROCESS_LOOPBACK_MODE_INCLUDE_TARGET_PROCESS_TREE;
        PROPVARIANT variant{};variant.vt=VT_BLOB;variant.blob.cbSize=sizeof(params);variant.blob.pBlobData=reinterpret_cast<BYTE*>(&params);
        auto completion=Microsoft::WRL::Make<CaptureActivation>();
        Microsoft::WRL::ComPtr<IActivateAudioInterfaceAsyncOperation> operation;
        audioCheck(ActivateAudioInterfaceAsync(VIRTUAL_AUDIO_DEVICE_PROCESS_LOOPBACK,__uuidof(IAudioClient),&variant,completion.Get(),&operation),"Process capture unavailable");
        if(WaitForSingleObject(completion->done,3000)!=WAIT_OBJECT_0)throw std::runtime_error("Process capture activation timed out");
        audioCheck(completion->result,"Process capture unsupported by Windows");client=completion->client;
        WAVEFORMATEX format{};format.wFormatTag=WAVE_FORMAT_PCM;format.nChannels=1;format.nSamplesPerSec=sampleRate;format.wBitsPerSample=16;format.nBlockAlign=2;format.nAvgBytesPerSec=sampleRate*2;
        audioCheck(client->Initialize(AUDCLNT_SHAREMODE_SHARED,AUDCLNT_STREAMFLAGS_LOOPBACK|AUDCLNT_STREAMFLAGS_AUTOCONVERTPCM|AUDCLNT_STREAMFLAGS_SRC_DEFAULT_QUALITY,1000000,0,&format,nullptr),"Process capture initialization failed");
        audioCheck(client->GetService(IID_PPV_ARGS(&capture)),"Process capture service unavailable");audioCheck(client->Start(),"Process capture start failed");
    }
    void drain(bool keep){
        if(!capture)return;
        UINT32 count=0;audioCheck(capture->GetNextPacketSize(&count),"Process capture stopped");
        while(count){
            BYTE* bytes=nullptr;DWORD flags=0;UINT32 frames=0;
            audioCheck(capture->GetBuffer(&bytes,&frames,&flags,nullptr,nullptr),"Process capture read failed");
            if(keep)for(UINT32 i=0;i<frames;i++)pending.push_back(flags&AUDCLNT_BUFFERFLAGS_SILENT?0:reinterpret_cast<int16_t*>(bytes)[i]);
            capture->ReleaseBuffer(frames);audioCheck(capture->GetNextPacketSize(&count),"Process capture stopped");
        }
        if(!keep)pending.clear();while(pending.size()>size_t(samples)*4)pending.pop_front();
    }
    void mix(std::array<int16_t,samples>& pcm,float gain){
        for(auto& sample:pcm){float background=0;if(!pending.empty()){background=float(pending.front());pending.pop_front();}
            background=low.process(high.process(background))*gain;
            // Limit the added background independently so it cannot overwhelm speech.
            sample=int16_t(std::clamp(float(sample)+std::clamp(background,-4500.f,4500.f),-32767.f,32767.f));
        }
    }
};
class GameBackground {
    std::atomic<bool> running{false},wanted{false};
    std::thread worker;std::mutex mutex;std::deque<std::array<int16_t,samples>> frames;
public:
    std::atomic<int> status{0}; // 0 paused, 1 ready, 2 unavailable
    ~GameBackground(){running=false;if(worker.joinable())worker.join();}
    void request(bool enabled){
        wanted=enabled;
        if(!enabled){std::lock_guard lock(mutex);frames.clear();}
        if(enabled&&!worker.joinable()){
            running=true;worker=std::thread([this]{
              try {
                ComScope com;GameAudioCapture capture;uint64_t retry=0,next=0;
                while(running){
                    try {
                        bool keep=wanted&&audio_host::localStreams==0&&audio_host::remoteStreams>0;
                        if(!keep){capture.close();status=0;Sleep(10);continue;}
                        if(!capture.active()){
                            if(now()<retry){Sleep(10);continue;}
                            capture.open();next=now();status=1;
                        }
                        capture.drain(keep);
                        if(now()>=next){
                            next=now()+20;std::array<int16_t,samples> pcm{};capture.mix(pcm,1);
                            std::lock_guard lock(mutex);if(wanted){if(frames.size()>=4)frames.pop_front();frames.push_back(pcm);}
                        }
                    }catch(...){capture.close();status=2;retry=now()+10000;}
                    Sleep(2);
                }
              } catch(...) {status=2;}
            });
        }
    }
    void mix(std::array<int16_t,samples>& pcm,float gain){
        std::lock_guard lock(mutex);if(frames.empty())return;
        auto background=frames.front();frames.pop_front();
        for(int i=0;i<samples;i++)pcm[i]=int16_t(std::clamp(float(pcm[i])+background[i]*gain,-32767.f,32767.f));
    }
};
