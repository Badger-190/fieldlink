#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit", objNull, [objNull]], ["_level", 1, [0]], ["_speaking", false, [true]], ["_enabled", false, [true]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _localHost = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_localHost && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (_level != floor _level || {_level < 0} || {_level > 3}) exitWith {};
if (serverTime - (_unit getVariable [FIELDLINK_QVAR(voice,lastReport), -100]) < 0.3) exitWith {};
_unit setVariable [FIELDLINK_QVAR(voice,lastReport), serverTime];
private _policy = [_unit,_unit getVariable [FIELDLINK_QVAR(voice,serverLevel),_level]] call FIELDLINK_FUNC(voice,communication);
if (_policy select 3) then {_unit setVariable [FIELDLINK_QVAR(voice,serverLevel), _level];} else {_level = _policy select 4;};
_unit setVariable [FIELDLINK_QVAR(voice,clientEnabled), _enabled];
if (!_speaking || {!_enabled} || {!FIELDLINK_VAR(voice,aiHearing)} || {!(_policy select 1)}) exitWith {};
if (serverTime - (_unit getVariable [FIELDLINK_QVAR(voice,lastHearing), -100]) < 1) exitWith {};
_unit setVariable [FIELDLINK_QVAR(voice,lastHearing), serverTime];
private _range = FIELDLINK_VOICE_RANGES select _level;
[_unit,_range] call FIELDLINK_FUNC(voice,hearAt);
