#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
{
    private _obj = _y;
    private _m = _obj getVariable ["fieldlink_jamming_move",[]];
    if (_m isNotEqualTo []) then {
        private _unit = _m select 0;
        if (isNull _unit || {!isPlayer _unit} || {!(_unit in allPlayers)} || {!alive _unit} || {!alive _obj} || {!isNull objectParent _unit} || {side group _unit != (_m select 8)} || {serverTime > (_m select 6)} || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) then {[_obj] call fieldlink_fnc_jamming_moveFinish;};
    };
} forEach fieldlink_jamming_registry;
