#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_target",objNull,[objNull]],["_data",[],[[]]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != owner _unit}) exitWith {};
if (_action == "activate") exitWith {
 if (!alive _unit || {isNull _target || {damage _target >= 1}} || {_unit distance _target > 4} || {_unit getVariable ["ACE_isUnconscious",false]}) exitWith {};
 private _module = _target getVariable ["fieldlink_emp_device",objNull];
 if (!isNull _module && {_module getVariable ["PlayerActivation",false]}) then {[_module,_target] call FIELDLINK_FUNC(emp,activate);};
};
if (isNull getAssignedCuratorLogic _unit || {isNull _target}) exitWith {};
if (_action == "protection") exitWith {
 if (count _data != 4) exitWith {};
 _data params ["_res","_type","_seconds","_intercom"];
 if (!(_res isEqualType 0) || {!finite _res} || {!(_intercom isEqualType 0)} || {!finite _intercom} || {!(_seconds isEqualType 0)} || {!finite _seconds} || {!(_type in ["","timer","repair"])}) exitWith {};
 _target setVariable ["fl_emp_resistance",_res max -1 min 100,true];
 _target setVariable ["fl_emp_recovery_type",_type,true];
 _target setVariable ["fl_emp_recovery_time",_seconds max -1 min 86400,true];
 _target setVariable ["fl_emp_intercom_resistance",_intercom max -1 min 100,true];
};
if (!(_action in ["pulse","device"]) || {count _data != 10}) exitWith {};
_data params ["_radius","_power","_mode","_cooldown","_reusable","_vehicles","_equipment","_intercom","_effects","_source"];
if (([_radius,_power,_mode,_cooldown] findIf {!(_x isEqualType 0) || {!finite _x}})>=0 || {!(_mode in [-1,0,1])} || {!([_reusable,_vehicles,_equipment,_intercom,_effects] isEqualTypeAll true)} || {!(_source isEqualType objNull)}) exitWith {};
if (!(typeOf _target in ["fieldlink_emp_zeus","fieldlink_emp_deviceZeus"])) exitWith {};
_target setVariable ["Radius",_radius max 1 min 10000];_target setVariable ["Power",_power max 0 min 100];
_target setVariable ["Mode",_mode];_target setVariable ["Cooldown",_cooldown max 1 min 86400];
_target setVariable ["Reusable",_reusable,true];_target setVariable ["Vehicles",_vehicles];_target setVariable ["Equipment",_equipment];_target setVariable ["Intercom",_intercom];_target setVariable ["Effects",_effects];
_target setVariable ["fieldlink_emp_source",_source];
if (_action == "pulse") then {[_target] call FIELDLINK_FUNC(emp,activate);} else {
 if (!isNull _source) then {
  _target setVariable ["PlayerActivation",true,true];_source setVariable ["fieldlink_emp_device",_target,true];
  [_source] remoteExecCall [FIELDLINK_QFUNC(emp,device),0,_source];
  fieldlink_emp_modules pushBackUnique _target;
  ["EMP device ready. Use Activate EMP device on the object. Its own pulse will not disable the carrier."] remoteExecCall [FIELDLINK_QFUNC(emp,notice),owner _unit];
 };
};
