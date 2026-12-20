#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_mode","list",[""]],["_id","",[""]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {(_d getVariable ["page",""]) != "uav"} || {fieldlink_tablet_role == ""} || {!("uav" in (fieldlink_tablet_access select 3))}) exitWith {};
if (_mode == "disconnect") exitWith {
 private _drone = getConnectedUAV player;
 if (isNull _drone) exitWith {["status","No drone connected."] call FIELDLINK_FUNC(tablet,web);};
 if (isRemoteControlling player) exitWith {["status","Release drone controls before disconnecting."] call FIELDLINK_FUNC(tablet,web);};
 private _ok = player connectTerminalToUAV objNull;
 ["status",(["Unable to disconnect. Check your equipped UAV terminal.","Drone disconnected."] select (_ok))] call FIELDLINK_FUNC(tablet,web);
 ["refresh"] call FIELDLINK_FUNC(tablet,uavLocal);
};
if !(_mode in ["list","refresh","locate","connect","terminal"]) exitWith {};
if (diag_tickTime-(_d getVariable ["uavRequestAt",-10]) < .2) exitWith {};
_d setVariable ["uavRequestAt",diag_tickTime];
private _token = if (_mode == "list") then {""} else {format ["%1:%2",diag_tickTime,random 1e6]};
if (_mode in ["connect","terminal","locate"]) then {
 _d setVariable ["uavPending",[_mode,_id,_token]];
 ["status","Checking drone..."] call FIELDLINK_FUNC(tablet,web);
 [_d,_token] spawn {disableSerialization; params ["_d","_token"]; uiSleep 6; if (!isNull _d && {((_d getVariable ["uavPending",[]]) param [2,""]) == _token}) then {_d setVariable ["uavPending",[]]; ["status","No drone reply. Try again."] call FIELDLINK_FUNC(tablet,web);};};
};
["uav",[([_mode,"list"] select (_mode == "refresh")),_id,_token]] call FIELDLINK_FUNC(tablet,request);
