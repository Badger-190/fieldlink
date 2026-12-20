#include "\z\fieldlink\addons\main\script_function.hpp"
// Config-backed devices use their own object as the authoritative controller.
params [["_object",objNull,[objNull]]];
if (!isServer || {is3DEN} || {isNull _object}) exitWith {false};
private _cfg = configOf _object;
if ((_object getVariable ["lf_isEMP",getNumber (_cfg >> "lf_isEMP")]) != 1) exitWith {false};
if (!isNull (_object getVariable ["fieldlink_emp_device",objNull])) exitWith {true};
private _range = _object getVariable ["lf_emp_range",if (isNumber (_cfg >> "lf_emp_range")) then {getNumber (_cfg >> "lf_emp_range")} else {500}];
private _power = _object getVariable ["lf_emp_strength",if (isNumber (_cfg >> "lf_emp_strength")) then {getNumber (_cfg >> "lf_emp_strength")} else {100}];
if (!(_range isEqualType 0) || {!finite _range} || {!(_power isEqualType 0)} || {!finite _power}) exitWith {[{"Fieldlink EMP device rejected: invalid range/strength"}] call FIELDLINK_FUNC(main,rptLog);false};
_object setVariable ["Radius",_range max 1 min 10000,true];
_object setVariable ["Power",_power max 1 min 100,true];
_object setVariable ["PlayerActivation",true,true];
_object setVariable ["fieldlink_emp_device",_object,true];
[_object] remoteExecCall [FIELDLINK_QFUNC(emp,device),0,_object];
[{format ["Fieldlink EMP config device registered: %1 radius=%2 strength=%3",typeOf _object,_range,_power]}] call FIELDLINK_FUNC(main,rptLog);
true
