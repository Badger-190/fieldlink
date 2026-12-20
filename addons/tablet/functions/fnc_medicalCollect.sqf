#include "\z\fieldlink\addons\main\script_function.hpp"
// Only the server can ask an owner for readings. Replies return to server only.
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_viewer","_ticket","_patients","_selected"];
private _rows = [];
{
 if (!isNull _x && {local _x}) then {_rows pushBack [_x,[_x,netId _x == _selected] call FIELDLINK_FUNC(tablet,medicalData)];};
} forEach (_patients select [0,32]);
[_viewer,_ticket,_rows] remoteExecCall ["fieldlink_fnc_tablet_medicalReply",2];
