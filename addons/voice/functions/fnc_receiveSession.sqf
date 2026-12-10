#include "..\script_component.hpp"
if (!hasInterface) exitWith {};
private _trusted = if (isRemoteExecuted) then {remoteExecutedOwner == 2} else {isServer};
if (!_trusted) exitWith {};
params [["_host", "", [""]], ["_port", 0, [0]], ["_id", 0, [0]], ["_key", "", [""]]];
if (!FIELDLINK_VAR(voice,enabled)) exitWith {};
private _result = FIELDLINK_EXTENSION callExtension format ["connect %1 %2 %3 %4 %5 %6", _host, _port, _id, _key, FIELDLINK_VAR(voice,inputDevice), FIELDLINK_VAR(voice,outputDevice)];
FIELDLINK_VAR(voice,clientStarted) = _result == "OK";
if (_result != "OK") then {hintSilent format ["Fieldlink: %1", _result];};
