#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit", objNull, [objNull]], ["_start", false, [true]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _localHost = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_localHost && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (_start && {!FIELDLINK_VAR(voice,allowDebug) || {!alive _unit}}) exitWith {};
if (_start && {!(([_unit] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {};
private _id = owner _unit;
if ((FIELDLINK_VAR(voice,sessions) getOrDefault [str _id, objNull]) isNotEqualTo _unit) exitWith {};
if (_start && {serverTime - (_unit getVariable [FIELDLINK_QVAR(voice,lastDebug), -100]) < 1}) exitWith {};
_unit setVariable [FIELDLINK_QVAR(voice,lastDebug), serverTime];
private _position = eyePos _unit;
private _range = FIELDLINK_VOICE_RANGES select (_unit getVariable [FIELDLINK_QVAR(voice,serverLevel), FIELDLINK_VOICE_DEFAULT_LEVEL]);
private _result = FIELDLINK_EXTENSION callExtension format ["debug %1 %2 %3 %4 %5 %6 1", _id, [0,1] select _start, _position select 0, _position select 1, _position select 2, _range];
private _response = [_start && {_result == "OK"}, _position, _result];
if (_localHost) then {_response call FIELDLINK_FUNC(voice,debugResponse);} else {_response remoteExecCall [FIELDLINK_QFUNC(voice,debugResponse), _unit];};
