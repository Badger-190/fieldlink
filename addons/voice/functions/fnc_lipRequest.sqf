#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_speaking",false,[true]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _host = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
private _policy = [_unit] call FIELDLINK_FUNC(voice,communication);
_speaking = _speaking && {alive _unit} && {(_policy select 1) || {_policy select 2}};
private _old = _unit getVariable ["fieldlink_voice_lips",[false,0,0]];
_unit setVariable ["fieldlink_voice_lips",[_speaking,serverTime,owner _unit],true];
if ((_old select 0) isNotEqualTo _speaking) then {
 [{format ["Fieldlink mouth activity: %1 speaking=%2",netId _unit,_speaking]}] call FIELDLINK_FUNC(main,rptLog);
};
