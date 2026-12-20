#include "\z\fieldlink\addons\main\script_function.hpp"
// Preserve the current area in overlaps; otherwise choose the first occupied phase.
params ["_index","_armed","_inside","_alive","_sameLife","_count"];
if (!_alive || {!_sameLife}) exitWith {[_index,false]};
private _matches = _inside;
if (_index in _matches) exitWith {[_index,true]};
private _next = _matches select {_x >= 0 && {_x < _count}};
if (_next isEqualTo []) exitWith {[_index,_armed]};
[_next select 0,true]
