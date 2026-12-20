#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_record","_unit","_targets",["_allowDebrief",true]];
if ((_record select 1) != side group _unit) exitWith {false};
private _uid = getPlayerUID _unit; private _author = _record select 6;
if (_author == _uid || {_allowDebrief && {_unit getVariable ["fieldlink_tablet_mapDebrief",false]}}) exitWith {true};
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_session param [2,""]) == "Battlefield Commander") exitWith {true};
if (_uid in (_record param [13,[]]) || {"side" in (_record param [13,[]])}) exitWith {true};
private _readers = _record param [13,[]];
if (_readers isNotEqualTo []) exitWith {(_targets findIf {(_x select 0) in _readers && {_uid in (_x select 2)}}) >= 0};
[_uid,_author,_targets] call FIELDLINK_FUNC(tablet,markerAudience)
