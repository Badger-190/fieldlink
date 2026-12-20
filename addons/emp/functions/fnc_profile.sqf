#include "\z\fieldlink\addons\main\script_function.hpp"
// Class properties override category defaults; explicit zero is valid.
params ["_object",["_class",""],["_mode",1]];
private _category = if (_class == "") then {[_object] call FIELDLINK_FUNC(emp,category)} else {"equipment"};
private _cfg = if (_class == "") then {configOf _object} else {configFile >> "CfgWeapons" >> _class};
if (!isClass _cfg && {_class != ""}) then {_cfg = configFile >> "CfgVehicles" >> _class;};
private _resistance = missionNamespace getVariable ["fieldlink_emp_resistance_"+_category,0];
if (isNumber (_cfg >> "fl_emp_resistance")) then {_resistance = getNumber (_cfg >> "fl_emp_resistance");};
private _override = _object getVariable ["fl_emp_resistance",-1];
if (_override >= 0) then {_resistance = _override;};
private _recovery = ["timer","repair"] select (_mode == 1 && {_category != "equipment"});
private _time = missionNamespace getVariable [["fieldlink_emp_arcadeTime","fieldlink_emp_equipmentTime"] select (_mode == 1),120];
if (_mode == 1) then {
 if (isText (_cfg >> "fl_emp_recovery_type")) then {_recovery = toLower getText (_cfg >> "fl_emp_recovery_type");};
 if (isNumber (_cfg >> "fl_emp_recovery_time")) then {_time = getNumber (_cfg >> "fl_emp_recovery_time");};
 private _overrideType = _object getVariable ["fl_emp_recovery_type",""];
 if (_overrideType in ["timer","repair"]) then {_recovery = _overrideType;};
 private _overrideTime = _object getVariable ["fl_emp_recovery_time",-1];
 if (_overrideTime >= 0) then {_time = _overrideTime;};
};
if (!(_recovery in ["timer","repair"])) then {_recovery = "timer";};
[_resistance max 0 min 100,_recovery,_time max 0 min 86400,_category]
