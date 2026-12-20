#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
private _trusted = if (isRemoteExecuted) then {remoteExecutedOwner == 2} else {isServer};
if (!_trusted) exitWith {};
params [["_host", "", [""]], ["_port", 0, [0]], ["_id", 0, [0]], ["_key", "", [""]], ["_musicKey", "", [""]]];
if (!FIELDLINK_VAR(voice,enabled)) exitWith {};
private _result = FIELDLINK_EXTENSION callExtension format ["connect %1 %2 %3 %4 %5 %6", _host, _port, _id, _key, FIELDLINK_VAR(voice,inputDevice), FIELDLINK_VAR(voice,outputDevice)];
FIELDLINK_VAR(voice,clientStarted) = _result == "OK";
if (_result != "OK") then {hintSilent format ["Fieldlink: %1", _result];};

if (count _musicKey == 64) then {private _musicPort = if (_port < 65535) then {_port+1} else {65534};private _musicResult = FIELDLINK_EXTENSION callExtension format ["music_connect %1 %2 %3 %4 %5",_host,_musicPort,_id,_musicKey,FIELDLINK_VAR(voice,outputDevice)];if (_musicResult != "OK") then {hintSilent ("Fieldlink music: "+_musicResult);};};
