#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",player,[objNull]]];
if (!hasInterface || {_unit isNotEqualTo player}) exitWith {[1,[]]};
private _pending = if (FIELDLINK_VAR(radios,pendingRestore) isEqualTo []) then {[]} else {FIELDLINK_VAR(radios,pendingRestore) select 1};
private _entries = [];
{
    _x params ["_location","_index","_class"];
    private _state = FIELDLINK_VAR(radios,clientStates) getOrDefault [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];
    private _match = _pending findIf {(_x select 0) == _location && {(_x select 1) == _index}};
    if (_match >= 0) then {_entries pushBack +(_pending select _match);} else {
        _entries pushBack [_location,_index,+_state,_class in [FIELDLINK_VAR(radios,shortSelected),FIELDLINK_VAR(radios,longSelected)]];
    };
} forEach ([_unit] call FIELDLINK_FUNC(radios,locations));
[1,_entries]
