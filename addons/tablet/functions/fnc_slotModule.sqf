#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic",["_units",[]],["_active",true]];
if (!isServer || {is3DEN} || {!_active} || {isNull _logic} || {_logic getVariable ["fieldlink_slotQueued",false]}) exitWith {};
_logic setVariable ["fieldlink_slotQueued",true];
[{!isNil "fieldlink_tablet_sessions"}, {
 params ["_logic"];if (isNull _logic) exitWith {};
 private _result = [_logic,parseSimpleArray (_logic getVariable ["fieldlink_slotPlan","[]"])] call FIELDLINK_FUNC(tablet,slotApply);
 [{format ["Fieldlink Squad Manager: %1",_result select 1]}] call FIELDLINK_FUNC(main,rptLog);
},[_logic]] call CBA_fnc_waitUntilAndExecute;
