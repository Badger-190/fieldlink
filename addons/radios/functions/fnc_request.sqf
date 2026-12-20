#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_action", ["_class",""], ["_data",[]]];
private _request = [player,_action,_class,_data];
if (isServer) then {_request call FIELDLINK_FUNC(radios,server);} else {_request remoteExecCall [FIELDLINK_QFUNC(radios,server),2];};
