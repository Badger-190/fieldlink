#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_viewer"];
private _side = side group _viewer;
private _audiences = [_viewer] call FIELDLINK_FUNC(tablet,commandTargets);
private _visibleMarkers = fieldlink_tablet_markers select {[_x,_viewer,_audiences] call FIELDLINK_FUNC(tablet,markerVisible) && {(_x select 3) < count (call fieldlink_fnc_tablet_catalog)}};
private _access = [_viewer] call fieldlink_fnc_tablet_access;
private _role = _access select 0; private _view = _access select 2; private _ownerUID = _access select 4;
if ((missionNamespace getVariable ["fieldlink_tablet_allowAllUnits",false]) && {_viewer getVariable ["fieldlink_tablet_allUnits",false]}) exitWith {[[_viewer] call FIELDLINK_FUNC(tablet,allUnitTracks),_visibleMarkers,[]]};
if (_view == "Air") exitWith {[[_viewer] call FIELDLINK_FUNC(tablet,airTracks),_visibleMarkers,[]]};
if (_view == "Armor") exitWith {[[_viewer] call FIELDLINK_FUNC(tablet,armorTracks),_visibleMarkers,[]]};
private _equipped = {params ["_u"]; alive _u && {(([_u,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")) || {((items _u + assignedItems _u) findIf {_x find "fieldlink_radio_" == 0}) >= 0}}};
private _tracks = [];
private _individuals = [];
// Explicit assignments take precedence. Native squads still work before setup.
private _ownGroup = group _viewer;
private _ownEntry = fieldlink_tablet_squads getOrDefault [_ownerUID,[]];
if (count _ownEntry >= 5 && {(_ownEntry select 4) == _side} && {_ownerUID != getPlayerUID _viewer || {(_ownEntry select 3) == _role}}) then {_ownGroup = _ownEntry select 0;};
{
 if (_x != _viewer && {side group _x == _side} && {[_x] call _equipped} && {[_view,"member",true,""] call fieldlink_fnc_tablet_trackAllowed}) then {
  _individuals pushBack _x;
  _tracks pushBack [_x,"member",getPosASL _x,getDir _x,name _x,"b_inf",assignedTeam _x,count units _ownGroup];
 };
} forEach units _ownGroup;
// Group markers follow actual tablet leaders, never an arbitrary engine leader.
{
 _y params ["_person","_personSide","_personRole",["_personBranch","Infantry"]];
 private _own = _x == _ownerUID || {_person == _viewer};
 if (_personSide == _side && {_personBranch == "Infantry" || {_personRole == "Battlefield Commander"} || {_view == "Battlefield Commander"}} && {[_person] call _equipped} && {[_view,"group",_own,_personRole] call fieldlink_fnc_tablet_trackAllowed}) then {
  private _icon = (["b_hq","b_inf"] select (_personRole == "Squad Leader"));
  if (_personRole == "Vehicle Commander") then {
   private _crew = fieldlink_tablet_armorCrews getOrDefault [_x,[]];
   private _type = if (_crew isNotEqualTo [] && {(_crew select 0) == _side}) then {_crew select 2 select 1} else {""};
   _icon = switch (_type) do {case "Artillery": {"b_art"};case "Mechanized": {"b_mech_inf"};default {"b_armor"};};
  };
  if (_personRole in ["Squadron Commander","Flight Commander"]) then {_icon = "b_air";};
  _tracks pushBack [_person,"group",getPosASL _person,getDir _person,groupId group _person+" | "+name _person,_icon,"MAIN",count units group _person];
 };
} forEach fieldlink_tablet_sessions;
// Vehicles only represent individually authorized members. No side-wide leak.
private _seen = [];
{
 private _vehicle = objectParent _x;
 if (!isNull _vehicle && {!(_vehicle in _seen)}) then {
  _seen pushBack _vehicle;
  private _icon = "b_motor_inf";
  if (_vehicle isKindOf "Tank") then {_icon = "b_armor";};
  if (getNumber (configOf _vehicle >> "artilleryScanner") > 0) then {_icon = "b_art";};
  if (_vehicle isKindOf "Helicopter") then {_icon = "b_air";};
  if (_vehicle isKindOf "Plane") then {_icon = "b_plane";};
  _tracks pushBack [_vehicle,"vehicle",getPosASL _vehicle,getDir _vehicle,_vehicle getVariable ["fieldlink_tablet_callsign",groupId _ownGroup],_icon,"MAIN",count crew _vehicle];
 };
} forEach _individuals;
private _contacts = [];
if (_view in ["Battlefield Commander","Platoon Leader"]) then {
 _contacts = (fieldlink_tablet_contacts select {(_x select 1) == _side && {serverTime-(_x select 3) < 60} && {!isNull (_x select 0)}}) apply {[_x select 2,_x select 4,_x select 3]};
};
[_tracks,_visibleMarkers,_contacts]
