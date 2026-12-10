#include "..\script_component.hpp"
// Server builds only friendly leadership tracks. Never grant app permissions.
params ["_viewer"];
private _side = side group _viewer;
private _tracks = [];
{
 _y params ["_person","_savedSide","_role",["_branch","Infantry"]];
 if (_savedSide == _side && {!isNull _person} && {alive _person} && {isPlayer _person} && {side group _person == _side} && {"fieldlink_tablet" in items _person} && {_role in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"]}) then {
  private _icon = "b_hq"; private _label = groupId group _person;
  if (_role == "Squad Leader") then {_icon = "b_inf";};
  if (_role in ["Squadron Commander","Flight Commander"]) then {_icon = "b_air";};
  if (_role == "Vehicle Commander") then {
   _icon = "b_armor";
   private _crew = fieldlink_tablet_armorCrews getOrDefault [_x,[]];
   if (_crew isNotEqualTo [] && {(_crew select 0) == _side}) then {
    _label = _crew select 2 select 0;
    _icon = switch (_crew select 2 select 1) do {case "Artillery": {"b_art"}; case "Mechanized": {"b_mech_inf"}; default {"b_armor"};};
   };
  };
  if (_branch == "Armor" && {_role == "Platoon Leader"}) then {
   private _platoon = fieldlink_tablet_armorPlatoons getOrDefault [_x,[]];
   if (_platoon isNotEqualTo [] && {(_platoon select 0) == _side}) then {_label = _platoon select 1 select 0;};
  };
  _tracks pushBack [_person,"group",getPosASL _person,getDir _person,_label+" | "+name _person,_icon,"MAIN",count units group _person];
 };
} forEach fieldlink_tablet_sessions;
_tracks
