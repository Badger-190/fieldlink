#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_obj",["_limit",4]];
if (isNull _obj || {isNull _unit}) exitWith {false};
private _p = _obj worldToModel (getPosATL _unit);
private _bounds = boundingBoxReal _obj;
if ((_obj getVariable ["fieldlink_hacking_kind",""]) == "tower") then {
 private _geometry = _obj getVariable ["fieldlink_hacking_bounds",[]];
 if (count _geometry == 4) then {
  _geometry params ["_origin","_forward","_up","_box"];
  private _delta = (getPosASL _unit) vectorDiff _origin;
  private _right = _forward vectorCrossProduct _up;
  _p = [_delta vectorDotProduct _right,_delta vectorDotProduct _forward,_delta vectorDotProduct _up];
  _bounds = _box;
 };
};
private _closest = [];
for "_i" from 0 to 2 do {_closest pushBack (((_p select _i) max ((_bounds select 0) select _i)) min ((_bounds select 1) select _i));};
(_p vectorDistance _closest) <= _limit
