#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_action",["_object",objNull],["_data",[]]];
private _d = findDisplay 15500;
private _zeus = !isNull _d && {!isNull findDisplay 312} && {_d getVariable ["curatorPanel",false]} && {_action in ["start","stop"]};
[player,_action,_object,_data,_zeus] remoteExecCall ["fieldlink_fnc_jamming_server",2];
