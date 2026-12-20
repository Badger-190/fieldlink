#include "\z\fieldlink\addons\main\script_function.hpp"
// Split at every polygon crossing, retaining only inside intervals. Concave-safe.
params ["_stroke","_area",["_outside",false]];
private _poly = ["points",_area] call FIELDLINK_FUNC(tablet,opsArea);
private _pts = _stroke select 1; private _out = [];
private _cross = {params ["_a","_b"]; (_a select 0)*(_b select 1)-(_a select 1)*(_b select 0)};
for "_i" from 1 to (count _pts-1) do {
 private _a = _pts select (_i-1); private _b = _pts select _i;
 private _dx = (_b select 0)-(_a select 0); private _dy = (_b select 1)-(_a select 1); private _length2 = _dx*_dx+_dy*_dy;
 if (_length2 > .000001) then {
  private _cuts = [0,1];
  {
   private _c = _x; private _e = _poly select ((_forEachIndex+1) mod count _poly);
   private _v = [(_e select 0)-(_c select 0),(_e select 1)-(_c select 1)]; private _q = [(_c select 0)-(_a select 0),(_c select 1)-(_a select 1)];
   private _den = [[_dx,_dy],_v] call _cross;
   if (abs _den > .000001) then {
    private _t = ([_q,_v] call _cross)/_den; private _u = ([_q,[_dx,_dy]] call _cross)/_den;
    if (_t > 0 && {_t < 1} && {_u >= 0 && {_u <= 1}}) then {_cuts pushBackUnique _t;};
   } else {
    if (abs ([_q,[_dx,_dy]] call _cross) < .0001) then {
     {private _t = (((_x select 0)-(_a select 0))*_dx+((_x select 1)-(_a select 1))*_dy)/_length2; if (_t > 0 && {_t < 1}) then {_cuts pushBackUnique _t;};} forEach [_c,_e];
    };
   };
  } forEach _poly;
  _cuts sort true;
  for "_j" from 1 to (count _cuts-1) do {
   private _lo = _cuts select (_j-1); private _hi = _cuts select _j; private _mid = (_lo+_hi)/2;
   if (_hi-_lo > .000001 && {(["inside",_poly,[(_a select 0)+_mid*_dx,(_a select 1)+_mid*_dy]] call FIELDLINK_FUNC(tablet,opsArea)) isNotEqualTo _outside}) then {_out pushBack ["line",[[(_a select 0)+_lo*_dx,(_a select 1)+_lo*_dy],[(_a select 0)+_hi*_dx,(_a select 1)+_hi*_dy]],_stroke param [2,0]];};
  };
 };
};
_out
