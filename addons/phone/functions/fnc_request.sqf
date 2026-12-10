#include "..\script_component.hpp"
params ["_action",["_target",""]];
private _args = [player,_action,_target];
if (isServer) then {_args call FIELDLINK_FUNC(phone,server);} else {_args remoteExecCall [FIELDLINK_QFUNC(phone,server),2];};
