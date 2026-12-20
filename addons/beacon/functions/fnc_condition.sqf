#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_target","_action"];
if (!([_unit] call fieldlink_fnc_beacon_available) || {isNull _target} || {!alive _target} || {isObjectHidden _target} || {(_target getVariable ["fieldlink_beacon_lock",[]]) isNotEqualTo []}) exitWith {false};
if (_action == "grab") exitWith {_unit distance _target <= 7 && {abs speed _target <= 1} && {_target getVariable ["fieldlink_beacon_stored",false]}};
if (!(_target isKindOf "fieldlink_rescue_beacon") || {_unit distance _target > 3} || {(_target getVariable ["fieldlink_beacon_busy",[]]) isNotEqualTo []}) exitWith {false};
private _active = _target getVariable ["fieldlink_beacon_active",false];
private _packed = !_active && {_target animationSourcePhase "deploy" < 0.01};
switch (_action) do {
 case "activate": {_packed};
 case "pack": {!_packed};
 case "move": {_packed};
 case "return": {_packed && {((nearestObjects [_target,["LandVehicle","Air","Ship"],7]) findIf {alive _x && {abs speed _x <= 1} && {!isNil {_x getVariable "fieldlink_beacon_stored"}} && {!(_x getVariable ["fieldlink_beacon_stored",true])} && {(_x getVariable ["fieldlink_beacon_lock",[]]) isEqualTo []}}) >= 0}};
 default {false};
}
