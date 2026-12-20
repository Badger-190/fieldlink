#include "\z\fieldlink\addons\main\script_function.hpp"
// Polygon geometry shared by validation, clipping, previews and phase progression.
// Existing mission rectangle records are read as four polygon corners.
params ["_mode","_area",["_p",[0,0]]];
private _points = _area;
if (_area isEqualType [] && {count _area in [4,5]} && {_area isEqualTypeAll 0}) then {
 _area params ["_x0","_y0","_x1","_y1",["_angle",0]];
 private _cx = (_x0+_x1)/2; private _cy = (_y0+_y1)/2; private _w = (_x1-_x0)/2; private _h = (_y1-_y0)/2;
 _points = [[-_w,-_h],[_w,-_h],[_w,_h],[-_w,_h]] apply {[_cx+(_x select 0)*cos _angle+(_x select 1)*sin _angle,_cy-(_x select 0)*sin _angle+(_x select 1)*cos _angle]};
};
if (_mode == "points") exitWith {_points};
private _cross = {params ["_a","_b","_c"]; ((_b select 0)-(_a select 0))*((_c select 1)-(_a select 1))-((_b select 1)-(_a select 1))*((_c select 0)-(_a select 0))};
private _on = {params ["_a","_b","_q"]; abs ([_a,_b,_q] call _cross) < .0001 && {(_q select 0) >= ((_a select 0) min (_b select 0))-.0001} && {(_q select 0) <= ((_a select 0) max (_b select 0))+.0001} && {(_q select 1) >= ((_a select 1) min (_b select 1))-.0001} && {(_q select 1) <= ((_a select 1) max (_b select 1))+.0001}};
private _n = count _points;
if (_mode == "valid") exitWith {
 if (!(_points isEqualType []) || {_n < 3 || {_n > 128}}) exitWith {false};
 if ((_points findIf {!(_x isEqualType []) || {count _x != 2} || {!(_x isEqualTypeAll 0)} || {(_x findIf {!finite _x}) >= 0}}) >= 0) exitWith {false};
 private _valid = true; private _area2 = 0;
 for "_i" from 0 to (_n-1) do {
  private _a = _points select _i; private _b = _points select ((_i+1) mod _n);
  if (abs ((_a select 0)-(_b select 0))+abs ((_a select 1)-(_b select 1)) < .01) exitWith {_valid = false;};
  _area2 = _area2+(_a select 0)*(_b select 1)-(_b select 0)*(_a select 1);
  for "_j" from (_i+1) to (_n-1) do {
   if (_j != (_i+1) && {!(_i == 0 && {_j == _n-1})}) then {
    private _c = _points select _j; private _e = _points select ((_j+1) mod _n);
    private _c1 = [_a,_b,_c] call _cross; private _c2 = [_a,_b,_e] call _cross;
    private _c3 = [_c,_e,_a] call _cross; private _c4 = [_c,_e,_b] call _cross;
    if ((_c1*_c2 < 0 && {_c3*_c4 < 0}) || {[_a,_b,_c] call _on} || {[_a,_b,_e] call _on} || {[_c,_e,_a] call _on} || {[_c,_e,_b] call _on}) exitWith {_valid = false;};
   };
  };
  if (!_valid) exitWith {};
 };
 _valid && {abs _area2 >= 2}
};
if (_mode == "inside") exitWith {
 private _inside = false; private _edge = false;
 for "_i" from 0 to (_n-1) do {
  private _a = _points select _i; private _b = _points select ((_i+1) mod _n);
  if ([_a,_b,_p] call _on) exitWith {_edge = true;};
  if (((_a select 1) > (_p select 1)) isNotEqualTo ((_b select 1) > (_p select 1))) then {
   if ((_p select 0) < ((_b select 0)-(_a select 0))*((_p select 1)-(_a select 1))/((_b select 1)-(_a select 1))+(_a select 0)) then {_inside = !_inside;};
  };
 };
 _edge || {_inside}
};
if (_mode == "triangles") exitWith {
 if (!(["valid",_points] call FIELDLINK_FUNC(tablet,opsArea))) exitWith {[]};
 private _poly = +_points; private _signed = 0;
 {private _b = _points select ((_forEachIndex+1) mod _n); _signed = _signed+(_x select 0)*(_b select 1)-(_b select 0)*(_x select 1);} forEach _points;
 private _sign = [-1,1] select (_signed > 0); private _tri = [];
 while {count _poly > 3} do {
  private _found = false; private _count = count _poly;
  for "_i" from 0 to (_count-1) do {
   private _a = _poly select ((_i+_count-1) mod _count); private _b = _poly select _i; private _c = _poly select ((_i+1) mod _count);
   private _turn = ([_a,_b,_c] call _cross)*_sign;
   if (abs _turn < .0001) exitWith {_poly deleteAt _i; _found = true;};
   if (_turn > 0) then {
    private _occupied = (_poly findIf {_x isNotEqualTo _a && {_x isNotEqualTo _b} && {_x isNotEqualTo _c} && {([_a,_b,_x] call _cross)*_sign >= -.0001} && {([_b,_c,_x] call _cross)*_sign >= -.0001} && {([_c,_a,_x] call _cross)*_sign >= -.0001}}) >= 0;
    if (!_occupied) exitWith {_tri append [_a,_b,_c]; _poly deleteAt _i; _found = true;};
   };
   if (_found) exitWith {};
  };
  if (!_found) exitWith {_tri = []; _poly = [];};
 };
 if (count _poly == 3) then {_tri append _poly;};
 _tri
};
if (_points isEqualTo []) exitWith {if (_mode == "center") then {[0,0]} else {0}};
private _xs = _points apply {_x select 0}; private _ys = _points apply {_x select 1};
if (_mode == "center") exitWith {[(selectMin _xs+selectMax _xs)/2,(selectMin _ys+selectMax _ys)/2]};
(selectMax _xs-selectMin _xs) max (selectMax _ys-selectMin _ys)
