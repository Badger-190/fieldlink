#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",player,[objNull]],["_snapshot",[],[[]]]];
if (!hasInterface || {_unit isNotEqualTo player} || {!local _unit}) exitWith {};
FIELDLINK_VAR(radios,pendingRestore) = [];
if (count _snapshot != 2 || {(_snapshot select 0) isNotEqualTo 1} || {!((_snapshot select 1) isEqualType [])}) exitWith {};
private _entries = _snapshot select 1;
if (count _entries > FIELDLINK_RADIO_POOL) exitWith {};
private _valid = _entries findIf {
    !(_x isEqualType []) || {count _x != 4} || {
        _x params ["_location","_index","_state","_active"];
        !(_location in [0,1,2,3,4]) || {!(_index isEqualType 0)} || {_index < 0 || {_index != floor _index}} || {!(_state isEqualType [])} || {!(count _state in [7,10])} || {!(_active isEqualType true)}
    }
};
if (_valid >= 0 || {_entries isEqualTo []}) exitWith {};
FIELDLINK_VAR(radios,pendingRestore) = [_unit,_entries,diag_tickTime + 120];
