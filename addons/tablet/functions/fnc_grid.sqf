#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_pos",["_digits",-1]];
if (_digits == -1) then {_digits = fieldlink_tablet_prefs param [6,6];};
private _cache = missionNamespace getVariable ["fieldlink_tablet_gridConfig",[]];
if (_cache isEqualTo [] || {(_cache select 0) != worldName}) then {
 private _grid = configFile >> "CfgWorlds" >> worldName >> "Grid";
 private _zoom = configNull; private _max = 1e30;
 {
  private _z = getNumber (_x >> "zoomMax");
  if (_z < _max) then {_zoom = _x; _max = _z;};
 } forEach configProperties [_grid,"isClass _x",true];
 private _fx = getText (_zoom >> "formatX"); private _fy = getText (_zoom >> "formatY");
 private _sx = getNumber (_zoom >> "stepX"); private _sy = getNumber (_zoom >> "stepY");
 private _numeric = _fx != "" && {_fy != ""} && {(toArray (_fx+_fy)) findIf {_x < 48 || {_x > 57}} < 0};
 private _spec = [];
 if (_numeric && {_sx != 0} && {_sy != 0}) then {
  // Arma's grid Y origin is measured from the map's top, not world zero.
  _spec = [getNumber (_grid >> "offsetX"),worldSize-getNumber (_grid >> "offsetY"),_sx/abs _sx,-_sy/abs _sy,(parseNumber _fx)*abs _sx,(parseNumber _fy)*abs _sy];
 };
 _cache = [worldName,_spec]; missionNamespace setVariable ["fieldlink_tablet_gridConfig",_cache];
};
private _spec = _cache select 1;
// Do not invent a numeric coordinate system for alphabetic/malformed terrain grids.
if (_spec isEqualTo []) exitWith {mapGridPosition _pos+" (native)"};
[_pos,_digits,_spec] call fieldlink_fnc_tablet_gridFormat
