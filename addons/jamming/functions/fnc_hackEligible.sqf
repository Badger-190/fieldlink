#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_obj"];
private _goal = [_unit,_obj] call fieldlink_fnc_jamming_hackGoal;
if (_goal == "") exitWith {false};
if (isNull _obj || {isObjectHidden _obj} || {!isNull attachedTo _obj} || {!isNull isVehicleCargo _obj} || {!([_unit,_obj,5] call fieldlink_fnc_jamming_near)}) exitWith {false};
_goal != "" && {_goal != "jammer" || {!([_unit,_obj,5] call fieldlink_fnc_jamming_access)}}
