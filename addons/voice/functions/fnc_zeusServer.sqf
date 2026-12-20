#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only by the existing authenticated peer updater. Camera reports expire.
params ["_unit","_peer"];
private _r = _unit getVariable [FIELDLINK_QVAR(voice,zeusReport),[]];
private _mode = 0; private _camera = [0,0,0]; private _target = objNull;
if (count _r == 5 && {!isNull getAssignedCuratorLogic _unit} && {serverTime-(_r select 3)<1} && {owner _unit == (_r select 4)} && {_unit getVariable [FIELDLINK_QVAR(voice,clientEnabled),false]}) then {
 _mode = _r select 0; _camera = _r select 1; _target = _r select 2;
};
private _second = [objNull,_unit] select (_mode == 2); if (_mode == 3 && {!isNull _target} && {alive _target}) then {_second = _target;};
private _pos = if (isNull _second) then {_camera} else {if (_second isKindOf "CAManBase") then {eyePos _second} else {AGLToASL (_second modelToWorld [0,0,1.5])}};
private _profile = if (isNull _second) then {[objNull,0,true]} else {if (_second isKindOf "CAManBase") then {[_second] call FIELDLINK_FUNC(voice,infantryPhoneProfile)} else {[objNull,_second] call FIELDLINK_FUNC(voice,vehicleProfile)}};
_profile params ["_vehicle","_cabin","_exposed"];
private _vehicleId = if (isNull _vehicle) then {"-"} else {netId _vehicle};
private _monitorPeer = if (_mode == 3 && {!isNull _second} && {isPlayer _second}) then {owner _second} else {0};
private _monitorVehicle = if (_mode == 3 && {!isNull _second} && {!(_second isKindOf "CAManBase")}) then {netId _second} else {"-"};
private _ic = if (!isNull _second && {_second isKindOf "CAManBase"}) then {[_second] call FIELDLINK_FUNC(voice,intercomProfile)} else {[2,true,false,1,false]};
FIELDLINK_EXTENSION callExtension format ["zeus_peer %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12 %13 %14 %15 %16 %17 %18 %19",_peer,_mode,_camera select 0,_camera select 1,_camera select 2,_pos select 0,_pos select 1,_pos select 2,_vehicleId,_cabin,parseNumber _exposed,parseNumber (!isNull _second),_monitorPeer,_monitorVehicle,_ic select 0,parseNumber (_ic select 1),0,1,parseNumber (_ic select 4)];
