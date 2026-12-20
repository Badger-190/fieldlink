#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object","_key"];
if (!isServer || {isNull _object}) exitWith {};
private _rows = _object getVariable ["fieldlink_emp_outages",[]];
if ((_rows findIf {(_x select 0) == _key}) < 0) exitWith {};
_object setVariable ["fieldlink_emp_outages",_rows select {(_x select 0) != _key},true];
private _faults = missionNamespace getVariable ["fieldlink_emp_radioFaults",createHashMap];
if (_key in _faults) then {_faults deleteAt _key;missionNamespace setVariable ["fieldlink_emp_radioFaults",_faults,true];};
if (_key == "*") then {
 if (_object isKindOf "Lamps_base") then {_object switchLight "AUTO";};
 private _before = _object getVariable ["fieldlink_emp_beforeEquipment",[]];
 if (count _before == 2) then {_object disableNVGEquipment (_before select 0);_object disableTIEquipment (_before select 1);};
 _object setVariable ["fieldlink_emp_repairHits",nil,true];
 _object setVariable ["fieldlink_emp_damageApplied",nil,true];
};
["fieldlink_emp_recovered",[_object,_key]] call CBA_fnc_globalEvent;
[{format ["Fieldlink EMP recovered: object=%1 item=%2",typeOf _object,_key]}] call FIELDLINK_FUNC(main,rptLog);
