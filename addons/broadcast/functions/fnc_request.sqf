#include "\z\fieldlink\addons\main\script_function.hpp"
// The hosted player shares the server machine. Only remote clients need RPC here.
if (!hasInterface || {isNull player}) exitWith {};
params ["_object","_action",["_value",[]],["_page",0]];
private _request=[player,_object,_action,_value,_page];
if (isServer) then {_request call FIELDLINK_FUNC(broadcast,server);} else {_request remoteExecCall [FIELDLINK_QFUNC(broadcast,server),2];};
