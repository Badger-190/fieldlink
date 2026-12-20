#pragma once
#include "save_store.hpp"
#include <algorithm>
#include <cctype>
namespace fieldlink_plans {
class Store {
 std::filesystem::path dir;
 std::mutex mutex;
 std::string pendingName,pending,reading;
 bool overwrite=false;
 static constexpr size_t limit=8*1024*1024;
 static void name(const std::string& s){
  if(s.empty()||s.size()>64||s.front()==' '||s.back()==' ')throw std::runtime_error("invalid plan filename");
  for(unsigned char c:s)if(!((c>='a'&&c<='z')||(c>='A'&&c<='Z')||(c>='0'&&c<='9')||c==' '||c=='_'||c=='-'))throw std::runtime_error("use letters, numbers, spaces, underscore or hyphen");
  std::string upper=s;for(auto& c:upper)c=static_cast<char>(std::toupper(static_cast<unsigned char>(c)));
  if(upper=="CON"||upper=="PRN"||upper=="AUX"||upper=="NUL"||(upper.size()==4&&(upper.substr(0,3)=="COM"||upper.substr(0,3)=="LPT")&&upper[3]>='0'&&upper[3]<='9'))throw std::runtime_error("reserved filename");
 }
 static void regular(const std::filesystem::path& p){auto a=GetFileAttributesW(p.c_str());if(a!=INVALID_FILE_ATTRIBUTES&&(a&(FILE_ATTRIBUTE_REPARSE_POINT|FILE_ATTRIBUTE_DIRECTORY)))throw std::runtime_error("plan path cannot be a link or directory");}
 void directory(){std::filesystem::create_directories(dir);auto a=GetFileAttributesW(dir.c_str());if(a==INVALID_FILE_ATTRIBUTES||(a&FILE_ATTRIBUTE_REPARSE_POINT))throw std::runtime_error("invalid Op Boards directory");}
 std::filesystem::path path(const std::string& s){name(s);return dir/(s+".flop");}
 void write(){
  directory();auto target=path(pendingName),temp=target,backup=target;temp+=L".tmp";backup+=L".bak";regular(target);regular(temp);regular(backup);
  if(!overwrite&&std::filesystem::exists(target))throw std::runtime_error("file exists; choose another name or overwrite explicitly");
  HANDLE f=CreateFileW(temp.c_str(),GENERIC_WRITE,0,nullptr,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,nullptr);if(f==INVALID_HANDLE_VALUE)throw std::runtime_error("Op Boards folder is not writable");
  DWORD written=0;bool ok=WriteFile(f,pending.data(),static_cast<DWORD>(pending.size()),&written,nullptr)&&written==pending.size()&&FlushFileBuffers(f);CloseHandle(f);
  if(!ok){DeleteFileW(temp.c_str());throw std::runtime_error("plan write failed");}
  if(std::filesystem::exists(target)&&overwrite)ok=ReplaceFileW(target.c_str(),temp.c_str(),backup.c_str(),0,nullptr,nullptr)!=0;
  else ok=MoveFileExW(temp.c_str(),target.c_str(),MOVEFILE_WRITE_THROUGH)!=0;
  if(!ok){DeleteFileW(temp.c_str());throw std::runtime_error("plan replacement failed; existing file preserved");}
 }
 public:
 explicit Store(std::filesystem::path folder):dir(std::move(folder)){}
 std::string command(const std::string& input){std::lock_guard<std::mutex> lock(mutex);auto split=input.find(' ');auto op=input.substr(0,split),arg=split==std::string::npos?"":input.substr(split+1);
  if(op=="planfile_begin"||op=="planfile_replace"){name(arg);pendingName=arg;pending.clear();overwrite=op=="planfile_replace";return "OK";}
  if(op=="planfile_chunk"){if(pendingName.empty()||pending.size()+arg.size()>limit)throw std::runtime_error("invalid plan transfer");pending+=arg;return "OK";}
  if(op=="planfile_commit"){if(pendingName.empty()||pending.empty())throw std::runtime_error("empty plan transfer");write();pendingName.clear();pending.clear();return "OK";}
  if(op=="planfile_list"){
   directory();std::vector<std::string> rows;
   for(const auto& e:std::filesystem::directory_iterator(dir)){
    if(e.path().extension()!=L".flop")continue;
    try{auto stem=e.path().stem().string();name(stem);regular(e.path());WIN32_FILE_ATTRIBUTE_DATA info{};if(!GetFileAttributesExW(e.path().c_str(),GetFileExInfoStandard,&info))continue;SYSTEMTIME t{};FileTimeToSystemTime(&info.ftLastWriteTime,&t);char date[32];sprintf_s(date,"%04u-%02u-%02u %02u:%02u UTC",t.wYear,t.wMonth,t.wDay,t.wHour,t.wMinute);rows.push_back("[\""+stem+"\",\""+date+"\"]");}catch(const std::exception&){}
   }
   std::sort(rows.begin(),rows.end());if(rows.size()>128)rows.resize(128);reading="[";for(size_t i=0;i<rows.size();++i){if(i)reading+=",";reading+=rows[i];}reading+="]";return std::to_string(reading.size());
  }
  if(op=="planfile_open"){directory();auto p=path(arg);regular(p);if(!std::filesystem::exists(p))return "MISSING";if(std::filesystem::file_size(p)>limit)throw std::runtime_error("plan file exceeds size limit");std::ifstream f(p,std::ios::binary);if(!f)throw std::runtime_error("plan read failed");reading=std::string(std::istreambuf_iterator<char>(f),{});if(f.bad())throw std::runtime_error("plan read failed");return std::to_string(reading.size());}
  if(op=="planfile_read"){size_t used=0;auto offset=std::stoull(arg,&used);if(used!=arg.size()||offset>reading.size())throw std::runtime_error("invalid plan read offset");return reading.substr(static_cast<size_t>(offset),3000);}
  throw std::runtime_error("unknown plan file command");
 }
};
inline std::string command(const std::string& s){static Store store(fieldlink_save::root().parent_path()/L"Op Boards");return store.command(s);}
}
