#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
private _all = (allMissionObjects "fieldlink_jammer") + vehicles + (missionNamespace getVariable ["fieldlink_hacking_targets",[]]);
private _targets = [];
{if ([_unit,_x] call fieldlink_fnc_jamming_hackEligible) then {_targets pushBackUnique _x;};} forEach _all;
_targets
