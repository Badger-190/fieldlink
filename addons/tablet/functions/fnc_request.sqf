#include "..\script_component.hpp"
params ["_action",["_payload",[]]];
[player,_action,_payload] remoteExecCall ["fieldlink_fnc_tablet_server",2];
