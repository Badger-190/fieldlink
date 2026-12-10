#include "..\script_component.hpp"
params ["_action",["_target",objNull],["_position",[]],["_heading",0],["_request",-1]];
if (!hasInterface || {isNull player}) exitWith {};
if (_action == "deploy" && {_position isEqualTo []}) exitWith {["start"] call FIELDLINK_FUNC(radios,boosterPlacement);};
if (isServer) then {[player,_action,_target,_position,_heading,_request] call FIELDLINK_FUNC(radios,boosterServer);} else {
    [player,_action,_target,_position,_heading,_request] remoteExecCall [FIELDLINK_QFUNC(radios,boosterServer),2];
};
