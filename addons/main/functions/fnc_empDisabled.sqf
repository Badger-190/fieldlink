#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object",["_key","*"],["_whole",true]];
if (isNull _object) exitWith {false};
private _rows = +(_object getVariable ["fieldlink_emp_outages",[]]);
private _radioFault = (missionNamespace getVariable ["fieldlink_emp_radioFaults",createHashMap]) getOrDefault [_key,[]];
if (_radioFault isNotEqualTo []) then {_rows pushBack _radioFault;};
if (_object isKindOf "CAManBase" && {_key != "*"} && {_key != "intercom"}) then {
 private _backpack = unitBackpack _object;
 if (!isNull _backpack && {_key == typeOf _backpack || {_key == (_backpack getVariable ["fieldlink_radios_identity",""])}}) then {
  {_rows pushBack [_key,_x select 1,_x select 2,_x select 3];} forEach (_backpack getVariable ["fieldlink_emp_outages",[]]);
 };
 if ((_key find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0) then {
  {_rows pushBack [_key,_x select 1,_x select 2,_x select 3];} forEach ((objectParent _object) getVariable ["fieldlink_emp_outages",[]] select {(_x select 0)=="*"});
 };
};
if (_rows isEqualTo []) exitWith {false};
private _keys = [_key];
if (_whole && {_key != "intercom"} && {!(_object isKindOf "CAManBase")}) then {_keys pushBack "*";};
if (_key != "*" && {_key != "intercom"}) then {
 private _cfg = configFile >> "CfgWeapons" >> _key;
 while {isClass _cfg} do {_keys pushBackUnique configName _cfg;_cfg = inheritsFrom _cfg;};
};
(_rows findIf {(_x select 0) in _keys && {(_x select 1)<0 || {serverTime<(_x select 1)}}}) >= 0
