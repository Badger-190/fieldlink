#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_m"];
private _d = ctrlParent _m; private _edit = _d getVariable ["opsEdit",false];
private _plan = []; private _indices = []; private _sel = _d getVariable ["opsPreview",[]];
if (_sel isEqualTo []) then {_sel = +fieldlink_tablet_opsSelection;};
if (fieldlink_tablet_debrief && {!_edit}) then {_sel = +_sel; _sel set [1,"all"];};
if (_edit && {fieldlink_tablet_role == "Battlefield Commander" || {_d getVariable ["planner",false]}}) then {_plan = fieldlink_tablet_opsDraft;} else {
 private _c = fieldlink_tablet_opsCache getOrDefault [_sel select 0,[]];
 if (_c isNotEqualTo [] && {count fieldlink_tablet_opsState >= 4}) then {
  private _i = (fieldlink_tablet_opsState select 3) findIf {(_x select 0) == (_sel select 0) && {(_x select 2) == (_c select 0)}};
  if (_i >= 0) then {_plan = _c select 1; private _idx = _sel select 2;
   if ((_sel select 1) == "command") then {_idx = fieldlink_tablet_opsState select 3 select _i select 4;};
   _indices = if ((_sel select 1) == "all") then {private _all = []; {_all pushBack _forEachIndex;} forEach (_plan select 3); _all} else {[_idx]};
  };
 };
};
if ((_d getVariable ["opsPreviewDraft",-1]) >= 0 && {fieldlink_tablet_role == "Battlefield Commander" || {_d getVariable ["planner",false]}}) then {_plan = fieldlink_tablet_opsDraft; _indices = [_d getVariable "opsPreviewDraft"];};
private _colors = [[1,.8,.2,1],[1,.2,.2,1],[.2,.55,1,1],[.2,.9,.35,1],[1,1,1,1],[1,.5,.1,1],[.8,.4,1,1],[.05,.05,.05,1]];
private _line = {params ["_s"]; private _p = _s select 1; for "_n" from 1 to (count _p-1) do {_m drawLine [_p select (_n-1),_p select _n,_colors select (_s param [2,0]),5];};};
private _marker = {params ["_mark"]; [_m,_mark,true,_edit && {(_d getVariable ["opsMarker",-1]) >= 0} && {_mark isEqualTo ((fieldlink_tablet_opsDraft select 2) param [_d getVariable ["opsMarker",-1],[]])},true] call FIELDLINK_FUNC(tablet,markerDraw);};
private _phaseColor = {
 params ["_index"]; private _h = ((_index*137.508) mod 360)/60; private _x = .8*(1-abs ((_h mod 2)-1));
 private _rgb = [[.8,_x,0],[_x,.8,0],[0,.8,_x],[0,_x,.8],[_x,0,.8],[.8,0,_x]] select floor _h;
 _rgb = _rgb apply {_x+.2}; _rgb pushBack 1; _rgb
};
private _regions = []; private _lines = []; private _marks = [];
private _cacheKey = str [_sel,_indices,(fieldlink_tablet_opsCache getOrDefault [_sel select 0,[-1]]) select 0,_d getVariable ["opsPreviewDraft",-1]];
if (_plan isNotEqualTo []) then {
 if (_edit || {(_sel select 1) == "all" && {(_d getVariable ["opsPreviewDraft",-1]) < 0}}) then {
  _lines = _plan select 1; _marks = _plan select 2;
  {_regions pushBack [_x select 2,_x select 0,_forEachIndex];} forEach (_plan select 3);
 } else {
  if (_cacheKey != (_m getVariable ["opsClipKey",""])) then {
   {
    if (_x >= 0 && {_x < count (_plan select 3)}) then {
     private _phase = _plan select 3 select _x; private _area = _phase select 2; _regions pushBack [_area,_phase select 0,_x];
     {_lines append ([_x,_area] call FIELDLINK_FUNC(tablet,opsClip));} forEach (_plan select 1);
     {if (["inside",_area,_x select 0] call FIELDLINK_FUNC(tablet,opsArea)) then {_marks pushBackUnique _x;};} forEach (_plan select 2);
    };
   } forEach _indices;
   _m setVariable ["opsClipKey",_cacheKey]; _m setVariable ["opsClipData",[_lines,_marks,_regions]];
  };
  (_m getVariable ["opsClipData",[[],[],[]]]) params ["_cachedLines","_cachedMarks","_cachedRegions"];
  _lines = _cachedLines; _marks = _cachedMarks; _regions = _cachedRegions;
 };
};
private _editing = _d getVariable ["opsEditingPhase",-1];
if (_edit && {_d getVariable ["opsSelect",false]} && {_editing >= 0}) then {_regions = _regions select {(_x select 2) != _editing};};
private _triCache = _m getVariable ["opsTriangles",createHashMap];
private _fill = {
 params ["_area","_color","_alpha"];
 private _key = str _area; private _tri = _triCache getOrDefault [_key,[]];
 if (_tri isEqualTo []) then {_tri = ["triangles",_area] call FIELDLINK_FUNC(tablet,opsArea); if (count _triCache > 64) then {_triCache = createHashMap;}; _triCache set [_key,_tri];};
 private _tint = +_color; _tint set [3,_alpha];
 if (_tri isNotEqualTo []) then {_m drawTriangle [_tri,_tint,"#(rgb,1,1,1)color(1,1,1,1)"];};
};
private _outline = {
 params ["_points","_color","_closed"];
 private _last = count _points-1;
 for "_i" from 0 to (_last-([1,0] select _closed)) do {
  private _a = _points select _i; private _b = _points select ((_i+1) mod count _points);
  _m drawLine [_a,_b,[0,0,0,.9],7]; _m drawLine [_a,_b,_color,4];
 };
};
{[_x select 0,[_x select 2] call _phaseColor,.12] call _fill;} forEach _regions;
private _points = _d getVariable ["opsPoints",[]]; private _closed = _d getVariable ["opsClosed",false]; private _selected = _d getVariable ["opsPoint",-1];
private _valid = _d getVariable ["opsValid",false]; private _phaseIndex = _d getVariable ["opsEditingPhase",-1];
if (_phaseIndex < 0) then {_phaseIndex = count (fieldlink_tablet_opsDraft select 3);};
private _color = [_phaseIndex] call _phaseColor;
if (_closed && {!_valid}) then {_color = [1,.1,.1,1];};
if (_edit && {_closed && {_valid}}) then {[_points,_color,.28] call _fill;};
_m setVariable ["opsTriangles",_triCache];
{[_x] call _line;} forEach _lines; {[_x] call _marker;} forEach _marks;
{
 _x params ["_area","_name","_index"]; private _vertices = ["points",_area] call FIELDLINK_FUNC(tablet,opsArea); private _c = [_index] call _phaseColor;
 [_vertices,_c,true] call _outline;
 _m drawIcon ["",_c,_vertices select 0,0,0,0,_name,2,.07,"RobotoCondensed"];
} forEach _regions;
if (_edit && {_d getVariable ["opsSelect",false]}) then {
 [_points,_color,_closed] call _outline;
 {
  private _size = [14,21] select (_forEachIndex == _selected);
  _m drawIcon ["\A3\ui_f\data\Map\Markers\Military\dot_CA.paa",_color,_x,_size,_size,0,[str (_forEachIndex+1),"Start"] select (_forEachIndex == 0),2,.045,"RobotoCondensed"];
 } forEach _points;
 private _cursor = _m getVariable ["cursor",[]];
 if (count _cursor >= 2 && {count _points > 0}) then {
  if (_selected >= 0 && {_selected < count _points}) then {
   private _n = count _points;
   if (_closed || {_selected > 0}) then {_m drawLine [_points select ((_selected+_n-1) mod _n),_cursor,[1,1,1,.9],3];};
   if (_closed || {_selected < _n-1}) then {_m drawLine [_cursor,_points select ((_selected+1) mod _n),[1,1,1,.9],3];};
  } else {if (!_closed) then {private _last = count _points-1; _m drawLine [_points select _last,_cursor,_color,3];};};
 };
};
