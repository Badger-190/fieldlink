#include "\z\fieldlink\addons\main\script_function.hpp"
// Server record: id,side,authorUID,name,type,pos,text,time,recipients,label,cancelled,revision,token.
params ["_order","_uid","_side"];
(_order select 1) == _side && {(_order select 2) == _uid || {((_order select 8) findIf {(_x select 0) == _uid}) >= 0}}
