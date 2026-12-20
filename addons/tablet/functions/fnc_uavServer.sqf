#include "\z\fieldlink\addons\main\script_function.hpp"
// Caller is authenticated by tablet_server. All directory and action targets recheck branch/side.
params ["_unit","_payload"];
_payload params [["_mode","",[""]],["_id","",[""]],["_token","",[""]]];
if !(_mode in ["list","locate","connect","terminal"]) exitWith {};
private _session = fieldlink_tablet_sessions getOrDefault [getPlayerUID _unit,[]];
private _branch = _session param [3,""];
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
if (_mode == "list") exitWith {
 if (diag_tickTime-(_unit getVariable ["fieldlink_tablet_uavListAt",-10]) < 1.5) exitWith {};
 _unit setVariable ["fieldlink_tablet_uavListAt",diag_tickTime];
 private _drones = (vehicles select {[_unit,_x,_branch] call FIELDLINK_FUNC(tablet,uavAllowed)}) apply {[_unit distance2D _x,netId _x,_x]};
 _drones sort true;
 private _total = count _drones; _drones resize (_total min 64);
 private _rows = _drones apply {
  private _drone = _x select 2; private _operators = UAVControl _drone; private _busy = [];
  for "_i" from 0 to (count _operators-2) step 2 do {private _operator = _operators select _i; private _seat = _operators select (_i+1); if (!isNull _operator && {_seat != ""}) then {_busy pushBack ((name _operator select [0,64])+" ("+_seat+")");};};
  [netId _drone,(getText (configOf _drone >> "displayName") select [0,96]),(groupId group driver _drone select [0,64]),round (fuel _drone*100),round ((1-damage _drone)*100),round (_unit distance2D _drone),_busy joinString ", "]
 };
 private _data = [getPlayerUID _unit,str side group _unit,_branch,_rows,_total];
 // Reply while this app is open so local terminal status can refresh too.
 ["uavList",_data] call _reply;
};
if (count _id > 64 || {count _token > 100} || {_token == ""}) exitWith {};
private _drone = objectFromNetId _id;
if (!([_unit,_drone,_branch] call FIELDLINK_FUNC(tablet,uavAllowed))) exitWith {["uavResult",[getPlayerUID _unit,str side group _unit,_branch,_mode,_id,_token,false]] call _reply;};
["uavResult",[getPlayerUID _unit,str side group _unit,_branch,_mode,_id,_token,true]] call _reply;
