#include "\z\fieldlink\addons\main\script_function.hpp"
// [blocked, intercom, ordinary-cabin loss, shared cabin]. Mirrors native policy.
params ["_source","_listener",["_distance",-1],["_externalSpeaker",false]];
private _a = if (_externalSpeaker) then {[_source,FIELDLINK_CABIN_OPEN,true]} else {[_source] call FIELDLINK_FUNC(voice,vehicleProfile)};
private _b = [_listener] call FIELDLINK_FUNC(voice,vehicleProfile);
_a params ["_av","_am","_ae"];
_b params ["_bv","_bm","_be"];
private _shared = !isNull _av && {_av isEqualTo _bv};
if (_shared) exitWith {[false,_am in [FIELDLINK_CABIN_ARMOR,FIELDLINK_CABIN_AIR,FIELDLINK_CABIN_OPEN_AIR],0,true]};
private _sealed = _am == FIELDLINK_CABIN_AIR || {_bm == FIELDLINK_CABIN_AIR} || {_am == FIELDLINK_CABIN_ARMOR && {!_ae}} || {_bm == FIELDLINK_CABIN_ARMOR && {!_be}};
if (_sealed) exitWith {[true,false,0,false]};
if (_distance < 0) then {_distance = (eyePos _source) distance (eyePos _listener);};
private _cabins = parseNumber (_am == FIELDLINK_CABIN_CAR && {!_ae}) + parseNumber (_bm == FIELDLINK_CABIN_CAR && {!_be});
private _loss = _cabins * linearConversion [FIELDLINK_CABIN_CLEAR_DISTANCE,FIELDLINK_CABIN_MUFFLED_DISTANCE,_distance,0,1,true];
[false,false,_loss,false]
