#include "\z\fieldlink\addons\main\script_function.hpp"
// Numeric map reference, grouped east/north, truncated to the containing cell.
params ["_pos","_digits","_spec"];
if (!(_digits in [6,8,10]) || {count _pos < 2} || {count _spec != 6}) exitWith {""};
_spec params ["_originX","_originY","_dirX","_dirY","_baseX","_baseY"];
private _width = _digits/2; private _cell = 10^(5-_width); private _mod = 10^_width;
private _axes = [((_pos select 0)-_originX)*_dirX+_baseX,((_pos select 1)-_originY)*_dirY+_baseY];
private _parts = _axes apply {
 private _n = ((floor (_x/_cell) mod _mod)+_mod) mod _mod;
 private _s = _n toFixed 0;
 while {count _s < _width} do {_s = "0"+_s;};
 _s
};
(_parts select 0)+" "+(_parts select 1)
