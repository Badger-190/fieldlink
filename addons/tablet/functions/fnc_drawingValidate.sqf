#include "\z\fieldlink\addons\main\script_function.hpp"
// Stroke: [kind, points, optional palette index]. Bounds protect rendering and network payloads.
params ["_stroke","_size"];
if (!(_stroke isEqualType []) || {!(count _stroke in [2,3])}) exitWith {false};
_stroke params ["_kind","_points"];
if (count _stroke == 3 && {!((_stroke select 2) isEqualType 0) || {!((_stroke select 2) in [0,1,2,3,4,5,6,7])}}) exitWith {false};
if (!(_kind in ["line","free"]) || {!(_points isEqualType [])} || {count _points < 2} || {count _points > 64} || {_kind == "line" && {count _points != 2}}) exitWith {false};
(_points findIf {!(_x isEqualType []) || {count _x != 2} || {!(_x isEqualTypeAll 0)} || {(_x findIf {!finite _x || {_x < 0} || {_x > _size}}) >= 0}}) < 0
