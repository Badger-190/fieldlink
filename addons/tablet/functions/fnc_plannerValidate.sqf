#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_file",["_terrain",worldName],["_size",worldSize]];
if !(_file isEqualType [] && {count _file == 4}) exitWith {false};
_file params ["_version","_world","_plan","_ids"];
if !(_version isEqualTo 1 && {_world isEqualType ""} && {_world == _terrain} && {[_plan,_size] call FIELDLINK_FUNC(tablet,opsValidate)}) exitWith {false};
if !(_ids isEqualType [] && {_ids isEqualTypeAll ""} && {count _ids == count (_plan select 3)} && {count (_ids arrayIntersect _ids) == count _ids}) exitWith {false};
(_ids findIf {count _x == 0 || {count _x > 96}}) < 0
