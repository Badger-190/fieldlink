#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_action",["_target",objNull],["_position",[]],["_heading",0],["_request",-1],["_item",""]];
if (!hasInterface || {isNull player}) exitWith {};
if (_action == "deploy" && {_position isEqualTo []}) exitWith {["start"] call FIELDLINK_FUNC(radios,boosterPlacement);};
if (isServer) then {[player,_action,_target,_position,_heading,_request,_item] call FIELDLINK_FUNC(radios,boosterServer);} else {
    [player,_action,_target,_position,_heading,_request,_item] remoteExecCall [FIELDLINK_QFUNC(radios,boosterServer),2];
};
