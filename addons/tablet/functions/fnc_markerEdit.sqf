#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure mouse gesture mathematics. Clamped scale; clockwise north-based heading.
params ["_original","_tool","_dx","_startWorld","_endWorld",["_planning",false]];
private _p = +_original;
switch (_tool) do {
 case "rotate": {
  private _pos = _original select 0;
  private _x = (_endWorld select 0)-(_pos select 0);private _y = (_endWorld select 1)-(_pos select 1);
  if (_x*_x+_y*_y > .0001) then {
   private _angle = _x atan2 _y;
   if (_planning && {(_original select 1) in [24,25]}) then {_angle = _angle-((_original select 3) max 0);};
   _p set [[3,9] select _planning,((_angle mod 360)+360) mod 360];
  };
 };
 case "resize": {_p set [8,(((_original param [8,1])*2^(((_dx max -800) min 800)/80)) max .5) min 3];};
 default {private _pos = _original select 0;_p set [0,[(_pos select 0)+(_endWorld select 0)-(_startWorld select 0),(_pos select 1)+(_endWorld select 1)-(_startWorld select 1),0]];};
};
_p
