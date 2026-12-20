#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_action",["_target",objNull],["_position",[]],["_heading",0],["_request",-1]];
if (!hasInterface || {isNull player}) exitWith {};
[player,_action,_target,_position,_heading,_request] remoteExecCall ["fieldlink_fnc_beacon_server",2];
