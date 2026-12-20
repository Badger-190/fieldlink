#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic",["_units",[]],["_activated",true]];
if (!isServer || {is3DEN} || {!_activated} || {isNull _logic} || {_logic getVariable ["fieldlink_orbatQueued",false]}) exitWith {};
_logic setVariable ["fieldlink_orbatQueued",true];
[{!isNil "fieldlink_tablet_sessions" && {time >= 0}}, {
 params ["_logic"];
 if (isNull _logic) exitWith {};
 private _data = parseSimpleArray (_logic getVariable ["fieldlink_orbatPlan","[]"]);
 private _result = [_logic,_data] call FIELDLINK_FUNC(tablet,orbatApply);
 [{format ["Fieldlink OrBat Manager: %1",_result select 1]}] call FIELDLINK_FUNC(main,rptLog);
},[_logic]] call CBA_fnc_waitUntilAndExecute;
