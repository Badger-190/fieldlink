#include "\z\fieldlink\addons\main\script_function.hpp"
// Adds narrowly authorized service/task/attachment tracks to any BFT view.
params ["_viewer","_tracks"];
private _side = side group _viewer; private _uid = getPlayerUID _viewer;
private _extra = [];
private _add = {
 params ["_object","_label","_icon","_kind"];
 if (isNull _object || {!alive _object}) exitWith {};
 if (!(_object isKindOf "CAManBase") && {(crew _object findIf {alive _x && {side group _x != _side}}) >= 0}) exitWith {};
 private _i = _extra findIf {(_x select 0) == _object};
 if (_i < 0) then {_extra pushBack [_object,_kind,getPosASL _object,getDir _object,_label,_icon,"MAIN",1];} else {
  private _r = _extra select _i; _r set [4,(_r select 4)+" | "+_label];
  if (_kind == "engineer") then {_r set [1,"engineer"]; _r set [5,_icon];};
 };
};
// An accepted air request adds the provider only for its requesting player.
{
 if ([_x select 1,_x select 2,_x select 6,_x select 9,_side,_uid] call FIELDLINK_FUNC(tablet,supportTrackAllowed)) then {
  private _s = fieldlink_tablet_sessions getOrDefault [_x select 4,[]];
  if (_s isNotEqualTo []) then {private _p = _s select 0;
   if ((_s select 1) == _side && {side group _p == _side} && {[_p,_x select 6] call FIELDLINK_FUNC(tablet,supportProvider)}) then {
    [if (objectParent _p isKindOf "Air") then {objectParent _p} else {_p},"SUPPORT: "+name _p+" | "+(_x select 6),"b_air","supportTrack"] call _add;
   };
  };
 };
} forEach fieldlink_tablet_supportRecords;
// Mechanized links are separate from both engine groups and Armor platoons.
private _access = [_viewer] call FIELDLINK_FUNC(tablet,access);
private _crewContext = if ((_access select 1) == "Armor") then {[_viewer] call FIELDLINK_FUNC(tablet,armorContext)} else {["",[]]};
{
 private _crewKey = _x; _y params ["_linkSide","_squadKey"];
 if (_linkSide == _side) then {
  private _c = fieldlink_tablet_armorCrews getOrDefault [_crewKey,[]];
  private _r = fieldlink_tablet_squads getOrDefault [_squadKey,[]];
  private _leader = fieldlink_tablet_sessions getOrDefault [_squadKey,[]];
  if (_c isNotEqualTo [] && {(_c select 0) == _side} && {(_c select 2 select 1) == "Mechanized"} && {count _r >= 6} && {(_r select 4) == _side} && {_leader isNotEqualTo []} && {(_leader select 2) == "Squad Leader"} && {(_leader select 3) == "Infantry"} && {side group (_leader select 0) == _side}) then {
   if ((_access select 4) == _squadKey) then {private _v = [_crewKey,_c] call FIELDLINK_FUNC(tablet,armorVehicle); [_v,"ATTACHED: "+(_c select 2 select 0),"b_mech_inf","attachment"] call _add;};
   if ((_crewContext select 0) == _crewKey) then {[_leader select 0,"ATTACHED SQUAD: "+(_r select 1 select 0),"b_inf","attachment"] call _add;};
  };
 };
} forEach fieldlink_tablet_mechanizedLinks;
// Every living same-side assigned engineer is visible, including outside platoons.
{
 private _p = _x;
 if (alive _p && {side group _p == _side} && {[_p] call FIELDLINK_FUNC(tablet,engineerEligible)}) then {
  private _services = fieldlink_tablet_engineerServices getOrDefault [str _side+":"+getPlayerUID _p,[]];
  private _label = "Engineer: "+name _p;
  if (_services isNotEqualTo []) then {_label = _label+" | "+(_services joinString ", ");};
  if (lifeState _p == "INCAPACITATED" || {_p getVariable ["ACE_isUnconscious",false]}) then {_label = _label+" (DOWN)";};
  private _object = vehicle _p;
  private _ctx = [_p] call FIELDLINK_FUNC(tablet,armorContext);
  if ((_ctx select 1) isNotEqualTo []) then {_object = [_ctx select 0,_ctx select 1] call FIELDLINK_FUNC(tablet,armorVehicle);};
  [_object,_label,"b_maint","engineer"] call _add;
 };
} forEach allPlayers;
// Optional server-side AI group catalogue, never enemy or mixed player groups.
if (missionNamespace getVariable ["fieldlink_tablet_trackAiGroups",false]) then {
 {
  private _g = _x; private _leader = leader _g;
  if (side _g == _side && {!isNull _leader} && {alive _leader} && {(units _g findIf {isPlayer _x}) < 0}) then {
   private _object = vehicle _leader;
   if ((_tracks findIf {(_x select 0) == _object || {vehicle (_x select 0) == _object}}) < 0 && {(_extra findIf {(_x select 0) == _object}) < 0}) then {
    private _icon = "b_inf";
    if (_object isKindOf "Air") then {_icon = ["b_air","b_plane"] select (_object isKindOf "Plane");} else {
     if (_object isKindOf "Tank") then {_icon = "b_armor";} else {if (_object isKindOf "LandVehicle") then {_icon = "b_mech_inf";};};
    };
    [_object,"AI: "+groupId _g,_icon,"group"] call _add;
    private _i = _extra findIf {(_x select 0) == _object};
    if (_i >= 0) then {(_extra select _i) set [7,{alive _x} count units _g];};
   };
  };
 } forEach allGroups;
};
// One marker per object. A mounted service marker replaces its individual dots.
private _objects = _extra apply {_x select 0};
(_tracks select {!((_x select 0) in _objects) && {isNull objectParent (_x select 0) || {!(objectParent (_x select 0) in _objects)}}})+_extra
