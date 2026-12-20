#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit", objNull, [objNull]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _localHost = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_localHost && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
private _last = _unit getVariable [FIELDLINK_QVAR(voice,lastRequest), -100];
if (serverTime - _last < 4) exitWith {};
_unit setVariable [FIELDLINK_QVAR(voice,lastRequest), serverTime];
private _id = owner _unit;
private _secret = FIELDLINK_EXTENSION callExtension format ["grant %1", _id];
if (count _secret != 64) exitWith {[{"Fieldlink: voice session could not be issued"}] call FIELDLINK_FUNC(main,rptLog);};
FIELDLINK_VAR(voice,sessions) set [str _id, _unit];
// Public identity only, never the session key. Used to ignore the speaker's body in acoustic rays.
_unit setVariable [FIELDLINK_QVAR(voice,peerId), str _id, true];
private _address = FIELDLINK_VAR(voice,serverHost);
if (_id == 2) then {_address = "127.0.0.1";};
private _musicSecret = FIELDLINK_EXTENSION callExtension format ["music_grant_peer %1",_id];
private _session = [_address, FIELDLINK_VAR(voice,serverPort), _id, _secret, _musicSecret];
if (_localHost) then {
    _session call FIELDLINK_FUNC(voice,receiveSession);
} else {
    _session remoteExecCall [FIELDLINK_QFUNC(voice,receiveSession), _unit];
};
