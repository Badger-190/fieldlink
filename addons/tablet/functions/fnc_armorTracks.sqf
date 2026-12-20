#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_viewer"];
private _side = side group _viewer; private _uid = getPlayerUID _viewer;
private _ctx = [_viewer] call FIELDLINK_FUNC(tablet,armorContext);
_ctx params ["_crewKey","_crew","_platoonKey","_platoon"];
private _keys = if (_platoon isEqualTo []) then {if (_crewKey == "") then {[]} else {[_crewKey]}} else {(_platoon select 1 select 2) apply {_x select 0}};
private _tracks = []; private _seen = [];
{
 private _key = _x; private _record = fieldlink_tablet_armorCrews getOrDefault [_key,[]];
 if (_record isNotEqualTo [] && {(_record select 0) == _side} && {_platoon isEqualTo [] || {(_record select 2 select 1) == (_platoon select 1 select 1)}}) then {
  private _last = [_key,_record] call FIELDLINK_FUNC(tablet,armorVehicle);
  private _ids = [_key]+((_record select 2 select 2) apply {_x select 0});
  private _vehicles = [];
  {if (getPlayerUID _x in _ids && {side group _x == _side} && {alive _x}) then {
   private _v = objectParent _x;
   if (!isNull _v && {alive _v} && {_v isKindOf "LandVehicle"} && {(crew _v findIf {alive _x && {side group _x != _side}}) < 0}) then {_vehicles pushBackUnique _v;};
  };} forEach allPlayers;
  if (_vehicles isEqualTo [] && {!isNull _last}) then {_vehicles pushBack _last;};
  {private _v = _x; if (!(_v in _seen)) then {
   _seen pushBack _v;
   private _icon = switch (_record select 2 select 1) do {case "Artillery": {"b_art"}; case "Mechanized": {"b_mech_inf"}; default {"b_armor"};};
   _tracks pushBack [_v,"vehicle",getPosASL _v,getDir _v,_record select 2 select 0,_icon,"MAIN",1+count (_record select 2 select 2)];
  };} forEach _vehicles;
 };
} forEach _keys;
// Include the platoon commander's vehicle without merging their engine group.
if (_platoonKey != "") then {
 private _leaders = allPlayers select {getPlayerUID _x == _platoonKey && {side group _x == _side} && {alive _x}};
 if (_leaders isNotEqualTo []) then {private _v = objectParent (_leaders select 0);
  if (!isNull _v && {_v isKindOf "LandVehicle"} && {alive _v} && {!(_v in _seen)}) then {_tracks pushBack [_v,"vehicle",getPosASL _v,getDir _v,(_platoon select 1 select 0)+" HQ","b_hq","MAIN",count crew _v]; _seen pushBack _v;};
 };
};
{
 _y params ["_p","_s","_role","_branch"];
 if (_s == _side && {!isNull _p} && {alive _p} && {isPlayer _p}) then {
  private _infantry = _branch == "Infantry" && {_role == "Squad Leader"};
  private _otherPlatoon = _branch == "Armor" && {_role == "Platoon Leader"} && {_x != _platoonKey} && {_x != _uid};
  if ((_infantry || {_otherPlatoon}) && {isNull objectParent _p || {!(objectParent _p in _seen)}}) then {
   private _label = groupId group _p;
   private _pr = fieldlink_tablet_armorPlatoons getOrDefault [_x,[]]; if (_otherPlatoon && {_pr isNotEqualTo []} && {(_pr select 0) == _side}) then {_label = _pr select 1 select 0;};
   _tracks pushBack [_p,"group",getPosASL _p,getDir _p,_label,(["b_hq","b_inf"] select (_infantry)),"MAIN",count units group _p];
  };
 };
} forEach fieldlink_tablet_sessions;
_tracks
