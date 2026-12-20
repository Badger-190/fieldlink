#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer || {!isRemoteExecuted}) exitWith {};
params [["_viewer",objNull,[objNull]],["_ticket",-1,[0]],["_rows",[],[[]]]];
if (isNull _viewer || {!alive _viewer} || {([_viewer,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}) exitWith {};
private _pending = _viewer getVariable ["fieldlink_tablet_medicalPending",[]];
if (count _pending != 4 || {(_pending select 0) != _ticket} || {diag_tickTime-(_pending select 1) > 5} || {group _viewer != (_pending select 2)}) exitWith {};
private _session = fieldlink_tablet_sessions getOrDefault [getPlayerUID _viewer,[]];
if ((_session param [0,objNull]) != _viewer || {(_session param [1,sideUnknown]) != side group _viewer} || {!("medic" in (([_viewer] call FIELDLINK_FUNC(tablet,access)) select 3))}) exitWith {};
private _out = [];
private _members = [_viewer] call FIELDLINK_FUNC(tablet,medicalMembers);
{
 if (_x isEqualType [] && {count _x == 2}) then {
  _x params ["_patient","_sample"];
  if (_patient isEqualType objNull && {!isNull _patient} && {_patient in (_pending select 3)} && {owner _patient == remoteExecutedOwner} && {_patient in _members} && {[_sample] call FIELDLINK_FUNC(tablet,medicalValidate)}) then {
   (_pending select 3) deleteAt ((_pending select 3) find _patient);
   _out pushBack [netId _patient,name _patient,getPosATL _patient,_sample,serverTime];
  };
 };
} forEach (_rows select [0,32]);
if (_out isNotEqualTo []) then {["medicalRows",[_ticket,_out]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _viewer];};
