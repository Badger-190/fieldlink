#include "\z\fieldlink\addons\main\script_function.hpp"
// Music-only bounded corner diffraction approximation. Indoor/terrain policy is unchanged.
params ["_from","_to","_source","_listener","_probe"];
private _body = attachedTo _source;if (isNull _body) then {_body = _source;};
private _sourceVehicle = objectParent _body;if (_body isKindOf "AllVehicles" && {!(_body isKindOf "CAManBase")}) then {_sourceVehicle = _body;};
private _listenerVehicle = objectParent _listener;if (_listener isKindOf "AllVehicles" && {!(_listener isKindOf "CAManBase")}) then {_listenerVehicle = _listener;};
private _ignoreSource = [_sourceVehicle,_body] select isNull _sourceVehicle;
private _ignoreListener = [_listenerVehicle,_listener] select isNull _listenerVehicle;
if (!isNull _listenerVehicle || {[_from,_ignoreSource] call FIELDLINK_FUNC(voice,enclosed)} || {[_to,_ignoreListener] call FIELDLINK_FUNC(voice,enclosed)}) exitWith {[_probe,false,_from]};
private _direct = _from distance _to;
private _blocked = {
 params ["_a","_b"];
 if (terrainIntersectASL [_a,_b]) exitWith {[objNull]};
 private _hits = lineIntersectsSurfaces [_a,_b,_ignoreSource,_ignoreListener,true,12,"VIEW","GEOM",false];
 _hits append (lineIntersectsSurfaces [_b,_a,_ignoreSource,_ignoreListener,true,12,"VIEW","GEOM",false]);
 private _objects = [];
 {private _o = _x select 3;if (isNull _o) then {_o = _x select 2;};
  if (_o isKindOf "House" || {_o isKindOf "Wall"} || {_o isKindOf "Rock"}) then {_objects pushBackUnique _o;};
 } forEach _hits;
 _objects
};
private _obstacles = [_from,_to] call _blocked;
// Check a narrow listening aperture before forcing a long detour around a gatepost.
// Whole segments must clear, so a wide wall cannot be bypassed by a single sample.
if (_obstacles isNotEqualTo []) then {
 private _side=vectorNormalized ((_to vectorDiff _from) vectorCrossProduct [0,0,1]);
 {
  private _offset=_side vectorMultiply _x;
  if (([_from vectorAdd _offset,_to vectorAdd _offset] call _blocked) isEqualTo []) exitWith {_obstacles=[];};
 } forEach [-0.35,0.35];
};
if (_obstacles isEqualTo []) exitWith {[[0,0,1],true,_from]};
// A bounded visibility graph follows clear segments, not the direct wall-capped probe.
// Discover additional blockers along candidate edges, at most six structures and 140 edges.
private _nodes = [_from,_to];private _expanded = [];private _edges = createHashMap;private _rays = 0;
private _add = {
 params ["_objects"];
 {if (!isNull _x && {count _expanded<6} && {!(_x in _expanded)}) then {
  _expanded pushBack _x;private _box=boundingBoxReal _x;private _a=_box select 0;private _b=_box select 1;private _object=_x;
  {private _p=_object modelToWorldWorld _x;_p set [2,((_from select 2)+(_to select 2))/2];_nodes pushBack _p;}
  forEach [[(_a select 0)-1.5,(_a select 1)-1.5,0],[(_b select 0)+1.5,(_a select 1)-1.5,0],[(_b select 0)+1.5,(_b select 1)+1.5,0],[(_a select 0)-1.5,(_b select 1)+1.5,0]];
 };} forEach _objects;
};
[_obstacles] call _add;
private _cost=[0,1e9];private _parent=[-1,-1];private _closed=[];
for "_step" from 0 to 51 do {
 private _current=-1;private _best=1e9;
 for "_i" from 0 to ((count _nodes)-1) do {private _c=_cost param [_i,1e9];if (!(_i in _closed) && {_c<_best}) then {_best=_c;_current=_i;};};
 if (_current<0 || {_current==1} || {_best>_direct+100} || {_rays>=140}) exitWith {};
 _closed pushBack _current;
 private _end=(count _nodes)-1;
 for "_j" from 0 to _end do {
  if (_j!=_current && {!(_j in _closed)} && {_rays<140}) then {
   private _a=_nodes select _current;private _b=_nodes select _j;
   private _candidate=_best+(_a distance _b);
   if (_candidate<(_cost param [_j,1e9]) && {_candidate<=_direct+100}) then {
    private _key=str ([_current min _j,_current max _j]);
    private _clear=_edges getOrDefault [_key,-1];
    if (_clear<0) then {private _hits=[_a,_b] call _blocked;_rays=_rays+1;_clear=parseNumber (_hits isEqualTo []);_edges set [_key,_clear];private _before=count _nodes;[_hits] call _add;if (count _nodes>_before) then {_closed=[];};};
    if (_clear==1) then {_cost set [_j,_candidate];_parent set [_j,_current];};
   };
  };
 };
};
private _length=_cost select 1;
if (_length>=1e9) exitWith {[[2,2,0.35],true,_from]};
private _last=_parent select 1;private _bends=0;private _index=_last;
while {_index>1 && {_bends<26}} do {_bends=_bends+1;_index=_parent select _index;};
private _excess=(_length-_direct) max 0;
private _loss=(0.22*_bends+_excess/120) min 2;
private _gain=exp (-0.24*_bends-_excess/80);
// Virtual origin carries arrival direction and full path length together to the mixer.
private _arrival=_to vectorAdd ((vectorNormalized ((_nodes select _last) vectorDiff _to)) vectorMultiply _length);
[[_loss,(0.3*_bends+_excess/90) min 2,_gain],true,_arrival]
