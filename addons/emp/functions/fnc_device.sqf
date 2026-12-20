#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object",["_attempt",0]];
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!hasInterface || {isNull _object}) exitWith {};

private _condition = "damage _target < 1 && {private _m = _target getVariable ['fieldlink_emp_device',objNull];!isNull _m && {_m getVariable ['PlayerActivation',false]} && {serverTime>=(_m getVariable ['fieldlink_emp_next',-1])} && {(_m getVariable ['Reusable',false]) || {!(_m getVariable ['fieldlink_emp_fired',false])}}}";
if (!(_object getVariable ["fieldlink_emp_deviceAction",false])) then {
_object setVariable ["fieldlink_emp_deviceAction",true];
_object addAction ["Activate EMP device",{params ["_target","_caller"];[_caller,"activate",_target,[]] remoteExecCall [FIELDLINK_QFUNC(emp,request),2];},nil,1.5,true,true,"",_condition,4];
};
if (!isNil "ace_interact_menu_fnc_addActionToObject" && {!(_object getVariable ["fieldlink_emp_deviceACE",false])}) then {
 private _action = ["fieldlink_emp_activate","Activate EMP device","",{[_player,"activate",_target,[]] remoteExecCall [FIELDLINK_QFUNC(emp,request),2];},compile _condition,{},[],{boundingCenter _target},4] call ace_interact_menu_fnc_createAction;
 [_object,0,[],_action] call ace_interact_menu_fnc_addActionToObject;
 _object setVariable ["fieldlink_emp_deviceACE",true];
};

if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu") && {!(_object getVariable ["fieldlink_emp_deviceACE",false])} && {_attempt < 40}) then {
 [{_this call FIELDLINK_FUNC(emp,device);},[_object,_attempt+1],0.25] call CBA_fnc_waitAndExecute;
};
