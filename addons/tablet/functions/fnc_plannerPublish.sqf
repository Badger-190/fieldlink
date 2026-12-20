#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure revision and active-phase policy. Caller authenticates and commits.
params ["_record","_file","_revision","_replacement","_terrain","_worldSize"];
if !([_file,_terrain,_worldSize] call FIELDLINK_FUNC(tablet,plannerValidate)) exitWith {[false,"Invalid plan or different terrain.",[]]};
private _plan = _file select 2; private _ids = _file select 3;
if ((_plan select 0) == "" || {(_plan select 3) isEqualTo []} || {((_plan select 3) findIf {(_x select 0) == ""}) >= 0}) exitWith {[false,"Name the operation and every phase before publishing.",[]]};
if (_record isNotEqualTo [] && {(_record select 4) != _revision}) exitWith {[false,"CONFLICT: The published version changed. Publish as a new operation or reopen the current version.",[]]};
private _phase = 0;
if (_record isNotEqualTo [] && {(_record select 5) isNotEqualTo []}) then {
 private _oldIds = _record param [9,[]];
 private _oldPhase = _record select 7;
 _phase = _ids find (_oldIds param [_oldPhase,""]);
 if (_phase < 0) then {_phase = _replacement;};
};
if !(_phase isEqualType 0 && {_phase == floor _phase} && {_phase >= 0} && {_phase < count _ids}) exitWith {[false,"The active phase was removed. Choose its replacement before publishing.",[]]};
[true,"",[_plan,_ids,_phase]]
