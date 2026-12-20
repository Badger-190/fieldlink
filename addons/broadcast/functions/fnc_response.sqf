#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {if (isRemoteExecuted) then {remoteExecutedOwner != 2} else {!isServer}}) exitWith {};
disableSerialization;
params ["_object","_message","_catalog","_indices","_count"];
private _d = uiNamespace getVariable ["fieldlink_broadcast_display",displayNull];
if (isNull _d || {(_d getVariable ["object",objNull]) != _object}) exitWith {};
if !(_d getVariable ["connected",false]) then { [{"Fieldlink broadcast panel received its first server reply."}] call FIELDLINK_FUNC(main,rptLog); };
_d setVariable ["connected",true];_d setVariable ["lastReply",diag_tickTime];_d setVariable ["timedOut",false];
_d setVariable ["notice",_message];_d setVariable ["catalog",_catalog];_d setVariable ["indices",_indices];_d setVariable ["total",_count];
["refresh",_d] call FIELDLINK_FUNC(broadcast,ui);
