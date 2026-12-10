#include "..\script_component.hpp"
// Liang-Barsky segment clipping. Returns disjoint polylines without joining gaps.
params ["_stroke","_rect"];
_rect params ["_xmin","_ymin","_xmax","_ymax"];
private _pts = _stroke select 1; private _out = [];
for "_i" from 1 to (count _pts-1) do {
 private _a = _pts select (_i-1); private _b = _pts select _i;
 private _dx = (_b select 0)-(_a select 0); private _dy = (_b select 1)-(_a select 1);
 private _lo = 0; private _hi = 1; private _ok = true;
 {
  _x params ["_p","_q"];
  if (abs _p < 0.000001) then {if (_q < 0) then {_ok = false;};} else {
   private _t = _q/_p; if (_p < 0) then {_lo = _lo max _t;} else {_hi = _hi min _t;};
  };
 } forEach [[-_dx,(_a select 0)-_xmin],[_dx,_xmax-(_a select 0)],[-_dy,(_a select 1)-_ymin],[_dy,_ymax-(_a select 1)]];
 if (_ok && {_lo <= _hi}) then {_out pushBack ["line",[[(_a select 0)+_lo*_dx,(_a select 1)+_lo*_dy],[(_a select 0)+_hi*_dx,(_a select 1)+_hi*_dy]],_stroke param [2,0]];};
};
_out
