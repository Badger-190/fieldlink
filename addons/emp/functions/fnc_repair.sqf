#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_target",objNull,[objNull]]];
if (!isServer || {isNull _unit} || {isNull _target} || {!isPlayer _unit}) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != owner _unit}) exitWith {};
if (!([_unit,_target] call FIELDLINK_FUNC(emp,repairAllowed)) || {_target getVariable ["fieldlink_emp_repairBusy",false]}) exitWith {["EMP repair requires an engineer/toolkit, proximity, and no outstanding vehicle hitpoint repairs."] remoteExecCall [FIELDLINK_QFUNC(emp,notice),owner _unit];};
_target setVariable ["fieldlink_emp_repairBusy",true,true];
["Repairing EMP electronics. Stay within 4 metres for 10 seconds."] remoteExecCall [FIELDLINK_QFUNC(emp,notice),owner _unit];
[_unit,_target] spawn {
 params ["_unit","_target"];
 private _end = serverTime+10;
 waitUntil {sleep 0.25;serverTime >= _end || {!alive _unit} || {_unit distance _target > 4} || {_unit getVariable ["ACE_isUnconscious",false]}};
 if ([_unit,_target] call FIELDLINK_FUNC(emp,repairAllowed) && {serverTime >= _end}) then {
  {if ((_x select 2) == "repair") then {[_target,_x select 0] call FIELDLINK_FUNC(emp,recover);};} forEach +(_target getVariable ["fieldlink_emp_outages",[]]);
  ["EMP electronics repaired."] remoteExecCall [FIELDLINK_QFUNC(emp,notice),owner _unit];
 } else {["EMP repair cancelled."] remoteExecCall [FIELDLINK_QFUNC(emp,notice),owner _unit];};
 _target setVariable ["fieldlink_emp_repairBusy",false,true];
};
