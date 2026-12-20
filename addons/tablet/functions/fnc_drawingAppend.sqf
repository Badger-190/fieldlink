#include "\z\fieldlink\addons\main\script_function.hpp"
// Keep a bounded continuous stroke, preserving its start and latest endpoint.
params ["_points","_point"];
private _out = +_points;
if (count _out >= 64) then {
 _out = [];
 for "_i" from 0 to (count _points-2) step 2 do {_out pushBack (_points select _i);};
 _out pushBack (_points param [count _points-1]);
};
_out pushBack _point;
_out
