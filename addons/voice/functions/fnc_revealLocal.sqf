#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params [["_listener", objNull, [objNull]], ["_speaker", objNull, [objNull]], ["_amount", 0, [0]], ["_heardPosition", [], [[]], 3]];
if (isNull _listener || {isNull _speaker} || {!local _listener} || {isPlayer _listener} || {!alive _listener}) exitWith {};
_amount = (_amount max 0) min 1.5;
if (_amount > 0 && {_listener knowsAbout _speaker < _amount}) then {_listener reveal [_speaker, _amount];};
[_listener, _speaker, _heardPosition] call FIELDLINK_FUNC(voice,investigate);
