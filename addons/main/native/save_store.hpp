#pragma once
#include <windows.h>
#include <wincrypt.h>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>
#include <mutex>
#include <stdexcept>
namespace fieldlink_save {
inline void anchor() {}
inline std::filesystem::path root() {
 HMODULE h=nullptr; if(!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS|GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,reinterpret_cast<LPCWSTR>(&anchor),&h)) throw std::runtime_error("save module unavailable");
 wchar_t path[32768];auto n=GetModuleFileNameW(h,path,32768);if(!n||n>=32768)throw std::runtime_error("save path unavailable");
 return std::filesystem::path(path).parent_path()/L"saves";
}
class Store {
 std::filesystem::path dir; std::string pendingName,pending,reading; std::mutex mutex;
 static constexpr size_t limit=1024*1024;
 static std::string encode(const std::string& name) {
  if(name.empty()||name.size()>96)throw std::runtime_error("invalid save name");
  std::string out;const char* hex="0123456789abcdef";
  for(unsigned char c:name){if(c<32)throw std::runtime_error("invalid save name");out+=hex[c>>4];out+=hex[c&15];}return out;
 }
 std::filesystem::path path(const std::string& name){return dir/(encode(name)+".flsave");}
 void directory(){std::filesystem::create_directories(dir);if(GetFileAttributesW(dir.c_str())&FILE_ATTRIBUTE_REPARSE_POINT)throw std::runtime_error("save folder cannot be a link");}
 static void regular(const std::filesystem::path& p){auto a=GetFileAttributesW(p.c_str());if(a!=INVALID_FILE_ATTRIBUTES&&(a&(FILE_ATTRIBUTE_REPARSE_POINT|FILE_ATTRIBUTE_DIRECTORY)))throw std::runtime_error("invalid save file");}
 void write(const std::string& name,const std::string& data){
  directory();auto target=path(name),temp=target;temp+=L".tmp";auto backup=target;backup+=L".bak";regular(target);regular(temp);regular(backup);
  DATA_BLOB in{static_cast<DWORD>(data.size()),reinterpret_cast<BYTE*>(const_cast<char*>(data.data()))},out{};
  if(!CryptProtectData(&in,L"Fieldlink save",nullptr,nullptr,nullptr,CRYPTPROTECT_UI_FORBIDDEN,&out))throw std::runtime_error("save encryption failed");
  std::vector<BYTE> encrypted(out.pbData,out.pbData+out.cbData);LocalFree(out.pbData);
  HANDLE f=CreateFileW(temp.c_str(),GENERIC_WRITE,0,nullptr,CREATE_ALWAYS,FILE_ATTRIBUTE_NORMAL,nullptr);
  if(f==INVALID_HANDLE_VALUE)throw std::runtime_error("save folder is not writable");DWORD written=0;
  bool ok=WriteFile(f,encrypted.data(),static_cast<DWORD>(encrypted.size()),&written,nullptr)&&written==encrypted.size()&&FlushFileBuffers(f);CloseHandle(f);
  if(!ok){DeleteFileW(temp.c_str());throw std::runtime_error("save write failed");}
  bool exists=std::filesystem::exists(target);
  ok=exists?ReplaceFileW(target.c_str(),temp.c_str(),backup.c_str(),0,nullptr,nullptr):MoveFileExW(temp.c_str(),target.c_str(),MOVEFILE_WRITE_THROUGH);
  if(!ok){DeleteFileW(temp.c_str());throw std::runtime_error("save replacement failed; previous file preserved");}
 }
 std::string read(const std::string& name){
  auto p=path(name);regular(p);if(!std::filesystem::exists(p))return "";
  auto size=std::filesystem::file_size(p);if(size>limit+65536)throw std::runtime_error("save exceeds size limit");
  std::ifstream f(p,std::ios::binary);std::vector<BYTE> data(static_cast<size_t>(size));if(!f.read(reinterpret_cast<char*>(data.data()),data.size()))throw std::runtime_error("save read failed");
  DATA_BLOB in{static_cast<DWORD>(data.size()),data.data()},out{};
  if(!CryptUnprotectData(&in,nullptr,nullptr,nullptr,nullptr,CRYPTPROTECT_UI_FORBIDDEN,&out))throw std::runtime_error("save damaged or belongs to another Windows account");
  std::string result(reinterpret_cast<char*>(out.pbData),out.cbData);LocalFree(out.pbData);if(result.size()>limit)throw std::runtime_error("save exceeds size limit");return result;
 }
 public:
 explicit Store(std::filesystem::path p):dir(std::move(p)){}
 std::string command(const std::string& input){std::lock_guard<std::mutex> lock(mutex);
  auto pos=input.find(' ');auto op=input.substr(0,pos);auto arg=pos==std::string::npos?"":input.substr(pos+1);
  if(op=="save_begin"){encode(arg);pendingName=arg;pending.clear();return "OK";}
  if(op=="save_chunk"){if(pendingName.empty()||pending.size()+arg.size()>limit)throw std::runtime_error("save transfer invalid or too large");pending+=arg;return "OK";}
  if(op=="save_commit"){if(pendingName.empty()||pending.empty())throw std::runtime_error("empty save transfer");write(pendingName,pending);pendingName.clear();pending.clear();return "OK";}
  if(op=="save_open"){reading=read(arg);return reading.empty()?"MISSING":std::to_string(reading.size());}
  if(op=="save_read"){size_t used=0;auto offset=std::stoull(arg,&used);if(used!=arg.size()||offset>reading.size())throw std::runtime_error("invalid read offset");return reading.substr(static_cast<size_t>(offset),3000);}
  return "ERROR Unknown save command";
 }
};
inline std::string command(const std::string& s){static Store store(root());return store.command(s);}
}
