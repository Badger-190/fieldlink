#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_action",["_payload",[]]];
if (_action in ["login","restoreCheck"]) then {
 [{format ["Fieldlink Tablet login request: action=%1 unit=%2 role/branch=%3 availableItem=%4",_action,netId player,_payload,[player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem)]}] call FIELDLINK_FUNC(main,rptLog);
};
[player,_action,_payload] remoteExecCall ["fieldlink_fnc_tablet_server",2];
