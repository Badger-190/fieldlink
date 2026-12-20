#include "\z\fieldlink\addons\main\script_function.hpp"
// Samples: [phase, closed phase, fully-open phase, acoustic opening weight].
params ["_samples",["_damage",[]]];
private _opening = 0;
{
 _x params ["_phase","_closed","_open","_weight"];
 if (abs (_open-_closed) > 0.001) then {_opening = _opening max ((((_phase-_closed)/(_open-_closed)) max 0 min 1)*(_weight max 0 min 1));};
} forEach _samples;
{_x params ["_value","_weight"];if (_value >= 0.95) then {_opening = _opening max (_weight max 0 min 1);};} forEach _damage;
_opening max 0 min 1
