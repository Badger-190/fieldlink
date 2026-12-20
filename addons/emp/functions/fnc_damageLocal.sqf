#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object","_hits"];
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!local _object || {isNull _object}) exitWith {};
{_object setHitIndex [_x select 0,0.95 max (_x select 1),false];} forEach _hits;
_object engineOn false;
_object setVariable ["fieldlink_emp_damageApplied",true,true];
