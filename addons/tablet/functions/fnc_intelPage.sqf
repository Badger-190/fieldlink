#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_server","_diary"];
_server params ["_mode","_serverPage","_serverCount","_serverRows"];
private _total = _serverCount+count _diary;
private _page = ((_server param [4,_serverPage]) max 0) min ((ceil (_total/50)-1) max 0);
private _start = _page*50;
private _rows = if (_start < _serverCount) then {+_serverRows} else {[]};
private _offset = (_start-_serverCount) max 0;
_rows append ((_diary select [_offset,50-count _rows]) apply {[_x select 0,_x select 1,false]});
["list",_page,_total,_rows]
