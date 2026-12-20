#include "\z\fieldlink\addons\main\script_function.hpp"
// Listening only. Never changes player, radio selection, or transmit permissions.
private _mode = missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusMode),1];
private _camera = curatorCamera;
if (isNull _camera || {isNull getAssignedCuratorLogic player} || {!FIELDLINK_VAR(voice,enabled)}) then {_mode = 0;};
private _target = objNull;
if (_mode == 3) then {
 private _selected = curatorSelected select 0;
 if (count _selected == 1) then {_target = _selected select 0;};
 if (!isNull _target && {!(_target isKindOf "CAManBase" || {_target isKindOf "LandVehicle"} || {_target isKindOf "Air"} || {_target isKindOf "Ship"}) || {!alive _target}}) then {_target = objNull;};
};
private _cameraPos = if (_mode > 0) then {getPosASL _camera} else {eyePos player};
private _cameraDir = if (_mode > 0) then {vectorDir _camera} else {vectorDir player};
private _second = [objNull,player] select (_mode == 2); if (_mode == 3) then {_second = _target;};
private _secondPos = if (isNull _second) then {_cameraPos} else {if (_second isKindOf "CAManBase") then {eyePos _second} else {AGLToASL (_second modelToWorld [0,0,1.5])}};
private _secondDir = if (isNull _second) then {_cameraDir} else {vectorDir _second};
private _profile = if (isNull _second) then {[objNull,0,true]} else {if (_second isKindOf "CAManBase") then {[_second] call FIELDLINK_FUNC(voice,infantryPhoneProfile)} else {[objNull,_second] call FIELDLINK_FUNC(voice,vehicleProfile)}};
_profile params ["_vehicle","_cabin","_exposed"];
private _vehicleId = if (isNull _vehicle) then {"-"} else {netId _vehicle};
FIELDLINK_VAR(voice,zeusListeners) = [[eyePos player,player],[_cameraPos,objNull],[_secondPos,_second]];
private _monitorPeer = if (_mode == 3 && {!isNull _target} && {isPlayer _target}) then {owner _target} else {0};
private _monitorVehicle = if (_mode == 3 && {!isNull _target} && {!(_target isKindOf "CAManBase")}) then {netId _target} else {"-"};
private _ic = if (!isNull _second && {_second isKindOf "CAManBase"}) then {[_second] call FIELDLINK_FUNC(voice,intercomProfile)} else {[2,true,false,1,false]};
FIELDLINK_EXTENSION callExtension format ["zeus_client %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12 %13 %14 %15 %16 %17 %18 %19 %20 %21 %22 %23 %24",_mode,_cameraPos select 0,_cameraPos select 1,_cameraPos select 2,_cameraDir select 0,_cameraDir select 1,_cameraDir select 2,_secondPos select 0,_secondPos select 1,_secondPos select 2,_secondDir select 0,_secondDir select 1,_secondDir select 2,_vehicleId,_cabin,parseNumber _exposed,parseNumber (!isNull _second),_monitorPeer,_monitorVehicle,_ic select 0,parseNumber (_ic select 1),0,1,parseNumber (_ic select 4)];
if (diag_tickTime >= (missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusNextReport),0]) || {_mode != (missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusLastMode),-1])}) then {
 FIELDLINK_VAR(voice,zeusNextReport) = diag_tickTime+.25;
 FIELDLINK_VAR(voice,zeusLastMode) = _mode;
 private _report = [player,_mode,_cameraPos,_target];
 if (isServer) then {_report call FIELDLINK_FUNC(voice,zeusRequest);} else {_report remoteExecCall [FIELDLINK_QFUNC(voice,zeusRequest),2];};
};
