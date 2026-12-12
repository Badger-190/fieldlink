#include "..\script_component.hpp"
params ["_listener","_source","_position"];
if (!isRemoteExecuted || {remoteExecutedOwner isNotEqualTo 2} || {isNull _listener} || {!local _listener}) exitWith {};
[_listener,_source,_position] call FIELDLINK_FUNC(voice,investigate);
