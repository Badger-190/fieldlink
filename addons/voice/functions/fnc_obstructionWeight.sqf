#include "\z\fieldlink\addons\main\script_function.hpp"
// Original acoustic weighting policy. Dimensions are bounding-box extents, not material thickness.
params ["_structure","_vehicle","_dimensions"];
if (_structure) exitWith {1};
if (_vehicle) exitWith {0.65};
if (count _dimensions != 3) exitWith {1};
private _size = _dimensions apply {abs _x}; _size sort true;
// Two narrow dimensions indicate poles/rails rather than a broad wall.
if ((_size select 1) <= 0.6) exitWith {0.15};
if ((_size select 2) <= 1.6) exitWith {0.35};
1
