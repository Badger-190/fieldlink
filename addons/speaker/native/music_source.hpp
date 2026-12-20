// Local MP3 decoding uses Windows Media Foundation, never a URL or remote player's path.
class MusicSource {
    std::mutex mutex;std::thread worker;std::atomic<bool> running{true};
    std::wstring folder;std::vector<std::filesystem::path> files;std::vector<std::string> names;
    struct Playlist {std::string name;std::vector<size_t> indices;};
    std::vector<Playlist> playlists;
    std::vector<size_t> allTracks;
    double cursor=0,duration=0;uint64_t generation=0;
    uint64_t folderRevision=0,revision=0;uint32_t speaker=0;int track=-1;bool playing=false,finished=false;
    std::string error;std::deque<MusicPcm> buffered;
    static std::wstring wide(const std::string& s){int n=MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,s.data(),int(s.size()),nullptr,0);if(!n)throw std::runtime_error("Invalid music folder");std::wstring w(n,L' ');MultiByteToWideChar(CP_UTF8,MB_ERR_INVALID_CHARS,s.data(),int(s.size()),w.data(),n);return w;}
    static std::string digest(const std::filesystem::path& path){
        std::ifstream file(path,std::ios::binary);if(!file)throw std::runtime_error("Cannot read music file");
        BCRYPT_ALG_HANDLE alg=nullptr;BCRYPT_HASH_HANDLE hash=nullptr;
        check(BCryptOpenAlgorithmProvider(&alg,BCRYPT_SHA256_ALGORITHM,nullptr,0));
        try{check(BCryptCreateHash(alg,&hash,nullptr,0,nullptr,0,0));std::array<char,65536> block{};
            while(file){file.read(block.data(),block.size());auto n=file.gcount();if(n)check(BCryptHashData(hash,reinterpret_cast<PUCHAR>(block.data()),ULONG(n),0));}
            if(!file.eof())throw std::runtime_error("Cannot finish reading music file");
            std::array<unsigned char,32> out{};check(BCryptFinishHash(hash,out.data(),ULONG(out.size()),0));BCryptDestroyHash(hash);BCryptCloseAlgorithmProvider(alg,0);return hex(out);
        }catch(...){if(hash)BCryptDestroyHash(hash);BCryptCloseAlgorithmProvider(alg,0);throw;}
    }
    std::filesystem::path playlistPath(const std::string& name){
        auto w=wide(name);if(name=="Main folder")throw std::runtime_error("Choose a different playlist name");if(w.empty()||w.size()>80||w==L"."||w==L".."||w.back()==L'.'||w.back()==L' '||w.find_first_of(L"<>:\"/\\|?*")!=std::wstring::npos||std::any_of(w.begin(),w.end(),[](wchar_t c){return c<32;}))throw std::runtime_error("Use a simple playlist name without path characters");
        auto base=w.substr(0,w.find(L'.'));std::transform(base.begin(),base.end(),base.begin(),::towupper);
        if(base==L"CON"||base==L"PRN"||base==L"AUX"||base==L"NUL"||(base.size()==4&&(base.substr(0,3)==L"COM"||base.substr(0,3)==L"LPT")&&base[3]>=L'0'&&base[3]<=L'9'))throw std::runtime_error("Reserved playlist name");
        if(folder.empty())throw std::runtime_error("Choose a music folder first");auto path=std::filesystem::path(folder)/w;
        if(std::filesystem::exists(path)&&(GetFileAttributesW(path.c_str())&FILE_ATTRIBUTE_REPARSE_POINT))throw std::runtime_error("Playlist cannot be a link");return path;
    }
public:
    MusicSource(){worker=std::thread([this]{loop();});}
    ~MusicSource(){running=false;if(worker.joinable())worker.join();}
    void setFolder(const std::string& value){
        std::wstring w=value.empty()?L"":wide(value);
        if(!w.empty()&&(w.size()<3||w[1]!=L':'||w[2]!=L'\\'||GetDriveTypeW(w.substr(0,3).c_str())==DRIVE_REMOTE))throw std::runtime_error("Choose a local absolute music folder");
        std::lock_guard lock(mutex);if(folder==w)return;folder=w;++folderRevision;++revision;++generation;allTracks.clear();cursor=0;duration=0;files.clear();names.clear();playlists.clear();buffered.clear();speaker=0;track=-1;playing=false;finished=false;error.clear();
    }
    void rescan(){std::lock_guard lock(mutex);++folderRevision;error.clear();}
    std::string playlistList(){std::lock_guard lock(mutex);std::string out="[";for(size_t i=0;i<playlists.size();i++){if(i)out+=",";out+=quoteSqf(playlists[i].name);}return out+"]";}
    std::string list(int playlist=0,bool indices=false,int offset=0){
        std::lock_guard lock(mutex);if(offset<0)return "[]";if(playlist< -1||(playlist>=0&&size_t(playlist)>=playlists.size()))return "[]";
        const auto& entries=playlist==-1?allTracks:playlists[playlist].indices;std::string out="[";size_t count=0;
        for(size_t i=size_t(offset);i<entries.size()&&count<64;i++,count++){auto index=entries[i];if(out.size()>1)out+=",";out+=indices?std::to_string(index):quoteSqf(names[index]);}return out+"]";
    }
    std::string count(int playlist){std::lock_guard lock(mutex);return std::to_string(playlist==-1?allTracks.size():(playlist>=0&&size_t(playlist)<playlists.size()?playlists[playlist].indices.size():0));}
    std::string timing(){std::lock_guard lock(mutex);return "["+std::to_string(speaker)+","+std::to_string(track)+","+std::to_string(revision)+","+std::to_string(cursor)+","+std::to_string(duration)+"]";}
    void seek(double seconds){std::lock_guard lock(mutex);if(!std::isfinite(seconds)||seconds<0||duration<=0||seconds>duration)throw std::runtime_error("Invalid seek position");cursor=seconds;++generation;buffered.clear();finished=false;}
    void retarget(uint32_t from,uint32_t to){std::lock_guard lock(mutex);if(!to||to>4096||speaker!=from)throw std::runtime_error("Music handoff is no longer current");speaker=to;}
    void createPlaylist(const std::string& name){std::lock_guard lock(mutex);auto path=playlistPath(name);if(std::filesystem::exists(path))throw std::runtime_error("Playlist already exists");if(playlists.size()>=32)throw std::runtime_error("Playlist limit reached");std::filesystem::create_directory(path);++folderRevision;}
    void addToPlaylist(int index,const std::string& name){std::lock_guard lock(mutex);if(index<0||size_t(index)>=files.size())throw std::runtime_error("Select a valid song");auto directory=playlistPath(name);if(!std::filesystem::is_directory(directory))throw std::runtime_error("Playlist does not exist");auto path=directory/files[index].filename();
        if(std::filesystem::exists(path)){if(digest(path)==digest(files[index]))return;path=directory/(files[index].stem().wstring()+L"_"+wide(digest(files[index]).substr(0,12))+L".mp3");}
        if(std::filesystem::exists(path)){if(digest(path)==digest(files[index]))return;throw std::runtime_error("Destination already exists");}
        std::filesystem::copy_file(files[index],path,std::filesystem::copy_options::none);++folderRevision;
    }
    void addCurrent(uint32_t emitter,const std::string& name){int selected;{std::lock_guard lock(mutex);if(!emitter||speaker!=emitter||track<0)throw std::runtime_error("Only your own music source can copy its current song");selected=track;}addToPlaylist(selected,name);}
    void deletePlaylist(const std::string& name){
        std::lock_guard lock(mutex);auto directory=playlistPath(name);if(!std::filesystem::is_directory(directory))throw std::runtime_error("Playlist does not exist");
        std::vector<std::filesystem::path> songs;
        for(const auto& entry:std::filesystem::directory_iterator(directory)){
            auto ext=entry.path().extension().wstring();std::transform(ext.begin(),ext.end(),ext.begin(),::towlower);
            if(!entry.is_regular_file()||ext!=L".mp3"||(GetFileAttributesW(entry.path().c_str())&FILE_ATTRIBUTE_REPARSE_POINT))throw std::runtime_error("Playlist contains other files or folders; keep these safe and manage it manually");
            songs.push_back(entry.path());
        }
        std::vector<std::pair<std::filesystem::path,std::filesystem::path>> saved;
        // Preserve and verify every song before removing anything from this folder.
        for(const auto& song:songs){auto hash=digest(song);auto destination=std::filesystem::path(folder)/song.filename();int suffix=0;
            while(std::filesystem::exists(destination)&&digest(destination)!=hash){destination=std::filesystem::path(folder)/(song.stem().wstring()+L"_"+wide(hash.substr(0,12))+(suffix?L"_"+std::to_wstring(suffix):L"")+L".mp3");++suffix;}
            if(!std::filesystem::exists(destination))std::filesystem::copy_file(song,destination,std::filesystem::copy_options::none);
            if(digest(destination)!=hash)throw std::runtime_error("Could not verify preserved song; playlist was not removed");saved.emplace_back(song,destination);
        }
        ++folderRevision;
        for(const auto& [song,destination]:saved){for(auto& path:files)if(path==song)path=destination;std::filesystem::remove(song);}
        std::filesystem::remove(directory);
    }
    void select(uint32_t id,int index,uint64_t epoch){
        std::lock_guard lock(mutex);if(speaker==id&&track==index&&revision==epoch)return;
        if(id&& (index<0||size_t(index)>=files.size()))throw std::runtime_error("Track unavailable; refresh the music library");
        speaker=id;track=index;revision=epoch;++generation;cursor=0;duration=0;finished=false;playing=false;buffered.clear();error.clear();
    }
    // Server station decoders select only a path obtained from the server catalog.
    std::filesystem::path fileAt(int index){std::lock_guard lock(mutex);if(index<0||size_t(index)>=files.size())throw std::runtime_error("Unknown server track");return files[index];}
    void selectFile(uint32_t id,const std::filesystem::path& path,uint64_t epoch){
        std::lock_guard lock(mutex);if(speaker==id&&revision==epoch&&!files.empty()&&files[0]==path)return;
        files={path};names={"Broadcast"};speaker=id;track=0;revision=epoch;++generation;cursor=0;duration=0;finished=false;playing=false;buffered.clear();error.clear();
    }
    void gate(bool enabled){std::lock_guard lock(mutex);playing=enabled&&speaker!=0;}
    void stop(){std::lock_guard lock(mutex);speaker=0;track=-1;++revision;++generation;cursor=0;duration=0;playing=false;finished=false;buffered.clear();}
    bool take(Frame& frame){std::lock_guard lock(mutex);if(!playing||buffered.empty())return false;frame.emitter=speaker;musicEncode(buffered.front(),frame);buffered.pop_front();cursor+=double(musicSamples)/musicRate;return true;}
    std::string status(){std::lock_guard lock(mutex);return "["+std::to_string(speaker)+","+((finished&&buffered.empty())?"true":"false")+","+quoteSqf(error)+"]";}
private:
    void loop()noexcept{
        try {
            ComScope com;audioCheck(MFStartup(MF_VERSION,MFSTARTUP_LITE),"Music decoder initialization failed");
            Microsoft::WRL::ComPtr<IMFSourceReader> reader;
            uint64_t appliedFolder=UINT64_MAX,applied=UINT64_MAX;std::deque<int16_t> pending;
            std::map<std::filesystem::path,std::tuple<uintmax_t,std::filesystem::file_time_type,std::string>> hashes;
            while(running){
                try {
                    std::wstring directory;std::filesystem::path file;uint64_t fr,rev;uint32_t id;double startAt;bool decode=false;
                    {std::lock_guard lock(mutex);directory=folder;fr=folderRevision;rev=generation;id=speaker;startAt=cursor;decode=playing&&buffered.size()<12&&!finished;if(track>=0&&size_t(track)<files.size())file=files[track];}
                    if(fr!=appliedFolder){
                        try {
                        std::vector<std::filesystem::path> scannedFiles;std::vector<std::string> scannedNames;std::vector<Playlist> scannedPlaylists;
                        auto label=[](const std::wstring& value){auto result=utf8(value.c_str());if(result.size()>96){size_t end=96;while(end>0&&(static_cast<unsigned char>(result[end])&0xc0)==0x80)--end;result.resize(end);}return result;};
                        auto scan=[&](const std::filesystem::path& path,const std::string& title){
                            std::vector<std::filesystem::path> found;
                            for(const auto& entry:std::filesystem::directory_iterator(path,std::filesystem::directory_options::skip_permission_denied)){
                                if(GetFileAttributesW(entry.path().c_str())&FILE_ATTRIBUTE_REPARSE_POINT)continue;
                                if(!entry.is_regular_file())continue;auto ext=entry.path().extension().wstring();std::transform(ext.begin(),ext.end(),ext.begin(),::towlower);
                                if(ext==L".mp3"){found.push_back(entry.path());std::sort(found.begin(),found.end());if(found.size()>4096)found.pop_back();}
                            }
                            std::sort(found.begin(),found.end());Playlist group;group.name=title;
                            for(const auto& song:found){auto name=label(song.stem().wstring());if(scannedFiles.size()>=4096)break;
                                group.indices.push_back(scannedFiles.size());scannedFiles.push_back(song);scannedNames.push_back(name);
                            }
                            if(!group.indices.empty()||title!="Main folder")scannedPlaylists.push_back(std::move(group));
                        };
                        if(!directory.empty()){
                            scan(directory,"Main folder");std::vector<std::filesystem::path> folders;
                            for(const auto& entry:std::filesystem::directory_iterator(directory))if(entry.is_directory()&&!(GetFileAttributesW(entry.path().c_str())&FILE_ATTRIBUTE_REPARSE_POINT))folders.push_back(entry.path());
                            std::sort(folders.begin(),folders.end());
                            for(const auto& path:folders){if(scannedPlaylists.size()>=32)break;scan(path,label(path.filename().wstring()));}
                        }
                        std::vector<std::string> identities;for(const auto& path:scannedFiles){auto size=std::filesystem::file_size(path);auto stamp=std::filesystem::last_write_time(path);auto found=hashes.find(path);if(found==hashes.end()||std::get<0>(found->second)!=size||std::get<1>(found->second)!=stamp)hashes[path]={size,stamp,digest(path)};identities.push_back(std::get<2>(hashes[path]));}
                        std::lock_guard lock(mutex);
                        if(fr==folderRevision){
                            std::vector<size_t> remap;for(size_t n=0;n<scannedFiles.size();n++){auto old=std::find(files.begin(),files.end(),scannedFiles[n]);if(old==files.end()){remap.push_back(files.size());files.push_back(scannedFiles[n]);names.push_back(scannedNames[n]);}else {auto index=size_t(old-files.begin());remap.push_back(index);names[index]=scannedNames[n];}}
                            for(auto& list:scannedPlaylists)for(auto& index:list.indices)index=remap[index];
                            allTracks.clear();std::set<std::string> seen;for(size_t n=0;n<remap.size();n++){if(seen.insert(identities[n]).second)allTracks.push_back(remap[n]);}
                            std::sort(allTracks.begin(),allTracks.end(),[&](size_t a,size_t b){return names[a]<names[b];});
                            playlists=std::move(scannedPlaylists);appliedFolder=fr;
                        }

                        }catch(...){std::lock_guard lock(mutex);if(fr!=folderRevision)continue;throw;}
                    }
                    if(rev!=applied){
                        reader.Reset();pending.clear();applied=rev;
                        if(id&&!file.empty()){
                            audioCheck(MFCreateSourceReaderFromURL(file.c_str(),nullptr,&reader),"Cannot open MP3");
                            Microsoft::WRL::ComPtr<IMFMediaType> type;audioCheck(MFCreateMediaType(&type),"Music media type failed");
                            type->SetGUID(MF_MT_MAJOR_TYPE,MFMediaType_Audio);type->SetGUID(MF_MT_SUBTYPE,MFAudioFormat_PCM);
                            type->SetUINT32(MF_MT_AUDIO_NUM_CHANNELS,1);type->SetUINT32(MF_MT_AUDIO_SAMPLES_PER_SECOND,musicRate);
                            type->SetUINT32(MF_MT_AUDIO_BITS_PER_SAMPLE,16);type->SetUINT32(MF_MT_AUDIO_BLOCK_ALIGNMENT,2);type->SetUINT32(MF_MT_AUDIO_AVG_BYTES_PER_SECOND,musicRate*2);
                            audioCheck(reader->SetCurrentMediaType(DWORD(MF_SOURCE_READER_FIRST_AUDIO_STREAM),nullptr,type.Get()),"MP3 resampling unavailable");
                            PROPVARIANT length;PropVariantInit(&length);double total=0;if(SUCCEEDED(reader->GetPresentationAttribute(DWORD(MF_SOURCE_READER_MEDIASOURCE),MF_PD_DURATION,&length))&&length.vt==VT_UI8)total=double(length.uhVal.QuadPart)/10000000.;PropVariantClear(&length);
                            if(startAt>0){PROPVARIANT point;PropVariantInit(&point);point.vt=VT_I8;point.hVal.QuadPart=LONGLONG(startAt*10000000.);audioCheck(reader->SetCurrentPosition(GUID_NULL,point),"MP3 seek failed");}
                            {std::lock_guard lock(mutex);if(generation==rev)duration=total;}

                        }
                    }
                    if(decode&&reader){
                        DWORD flags=0;Microsoft::WRL::ComPtr<IMFSample> sample;
                        audioCheck(reader->ReadSample(DWORD(MF_SOURCE_READER_FIRST_AUDIO_STREAM),0,nullptr,&flags,nullptr,&sample),"MP3 decode failed");
                        if(sample){Microsoft::WRL::ComPtr<IMFMediaBuffer> buffer;audioCheck(sample->ConvertToContiguousBuffer(&buffer),"MP3 buffer failed");BYTE* data=nullptr;DWORD length=0;audioCheck(buffer->Lock(&data,nullptr,&length),"MP3 buffer lock failed");
                            auto pcm=reinterpret_cast<int16_t*>(data);pending.insert(pending.end(),pcm,pcm+length/2);buffer->Unlock();}
                        std::lock_guard lock(mutex);
                        if(generation==rev){
                            while(pending.size()>=musicSamples){MusicPcm pcm{};for(auto& x:pcm){x=pending.front();pending.pop_front();}buffered.push_back(pcm);}
                            if(flags&MF_SOURCE_READERF_ENDOFSTREAM){if(!pending.empty()){MusicPcm pcm{};for(size_t i=0;!pending.empty();i++){pcm[i]=pending.front();pending.pop_front();}buffered.push_back(pcm);}finished=true;}
                        }
                    }
                }catch(const std::exception& ex){std::lock_guard lock(mutex);error=ex.what();playing=false;finished=true;appliedFolder=folderRevision;}
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }
            reader.Reset();MFShutdown();
        }catch(const std::exception& ex){std::lock_guard lock(mutex);error=ex.what();}
    }
};
