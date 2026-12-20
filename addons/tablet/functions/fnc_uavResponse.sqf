#include "\z\fieldlink\addons\main\script_function.hpp"
// Only reached through the server-authenticated tablet response handler.
disableSerialization;
params ["_kind","_data"];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {(_d getVariable ["page",""]) != "uav"} || {!alive player} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {fieldlink_tablet_role == ""}) exitWith {};
_data params ["_uid","_side","_branch"];
if (_uid != getPlayerUID player || {_side != str side group player} || {_branch != (fieldlink_tablet_access select 1)}) exitWith {};
if (_kind == "uavList") exitWith {
 private _rows = (_data select 3) apply {private _r = +_x; private _drone = objectFromNetId (_r select 0); _r pushBack (!isNull _drone && {player isUAVConnectable [_drone,false]}); _r pushBack (!isNull _drone && {getConnectedUAV player == _drone}); _r};
 ["uav",[_branch,_rows,_data select 4]] call FIELDLINK_FUNC(tablet,web);
};
_data params ["_uid","_side","_branch","_mode","_id","_token","_allowed"];
if ((_d getVariable ["uavPending",[]]) isNotEqualTo [_mode,_id,_token]) exitWith {};
_d setVariable ["uavPending",[]];
private _drone = objectFromNetId _id;
if (!_allowed || {!([player,_drone,_branch] call FIELDLINK_FUNC(tablet,uavAllowed))}) exitWith {["status","Drone unavailable for your branch or side."] call FIELDLINK_FUNC(tablet,web); ["refresh"] call FIELDLINK_FUNC(tablet,uavLocal);};
if (_mode == "locate") exitWith {
 private _pos = getPosATL _drone;
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
 _d setVariable ["medicalPosition",[_pos,"DRONE: "+getText (configOf _drone >> "displayName")]];
 uiNamespace setVariable ["fieldlink_tablet_view",[worldName,.05,_pos]];
 ["restore",_d] call FIELDLINK_FUNC(tablet,view);
};
if (isRemoteControlling player) exitWith {["status","Release your current drone controls before connecting."] call FIELDLINK_FUNC(tablet,web);};
if (!(player isUAVConnectable [_drone,false])) exitWith {["status","Equip a compatible UAV terminal in your GPS slot. Mission connection restrictions also apply."] call FIELDLINK_FUNC(tablet,web);};
if (!(player connectTerminalToUAV _drone)) exitWith {["status","Connection failed. Check the UAV terminal and drone availability."] call FIELDLINK_FUNC(tablet,web);};
if (_mode == "terminal") then {
 _d closeDisplay 2;
 [_drone,_branch] spawn {params ["_drone","_branch"]; uiSleep .1; if (alive player && {getConnectedUAV player == _drone} && {fieldlink_tablet_role != ""} && {(_branch == (fieldlink_tablet_access select 1))} && {[player,_drone,_branch] call FIELDLINK_FUNC(tablet,uavAllowed)}) then {player action ["UAVTerminalOpen",player];};};
} else {["status","Connected. Open terminal for camera, waypoints and control."] call FIELDLINK_FUNC(tablet,web); ["refresh"] call FIELDLINK_FUNC(tablet,uavLocal);};
