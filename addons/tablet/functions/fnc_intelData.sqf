#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_records","_side","_payload"];
_payload params [["_mode","list",[""]],["_value",0]];
if (_mode == "list") exitWith {
 if (!(_value isEqualType 0) || {!finite _value}) exitWith {[]};
 private _rows = [];
 {private _record = _records get _x; if (count _record >= 3 && {_side in (_record select 2)}) then {_rows pushBack [_x,_record select 0,(_record param [3,[]]) isNotEqualTo []];};} forEach keys _records;
 _rows sort true;
 private _page = (floor _value max 0) min (ceil (count _rows/50)-1 max 0);
 ["list",_page,count _rows,_rows select [_page*50,50],floor _value max 0]
};
if (_mode == "read") exitWith {
 if (!(_value isEqualType "") || {count _value > 100}) exitWith {[]};
 private _record = _records getOrDefault [_value,[]];
 if (count _record < 3 || {!(_side in (_record select 2))}) exitWith {["missing",_value]};
 ["read",_value,_record select 0,_record select 1,(_record param [3,[]]) isNotEqualTo []]
};

[]
