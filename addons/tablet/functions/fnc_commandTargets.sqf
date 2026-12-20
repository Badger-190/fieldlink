#include "\z\fieldlink\addons\main\script_function.hpp"
// Resolve current recipients from authenticated sessions and applied formations.
params ["_unit"];
private _side = side group _unit; private _people = [];
{if ((_y select 1) == _side && {!isNull (_y select 0)} && {isPlayer (_y select 0)} && {side group (_y select 0) == _side}) then {_people pushBack [_x,_y];};} forEach fieldlink_tablet_sessions;
private _mission = [_side] call FIELDLINK_FUNC(tablet,orbatMissionTargets);
private _managedGroups = _mission select 1;
private _direct = createHashMap;
private _targets = [["side","Entire side",_people apply {_x select 0}]];
{private _branch = _x; _targets pushBack ["branch:"+_branch,_branch,(_people select {(_x select 1 select 3) == _branch}) apply {_x select 0}];} forEach ["Infantry","Armor","Air"];
{
 _x params ["_uid","_s"]; _s params ["_p","_sSide","_role","_branch"];
 _targets pushBack ["person:"+_uid,name _p+" ("+_role+")",[_uid]];
 private _members = [_uid]; private _name = groupId group _p;
 if (_branch == "Infantry" || {_role == "Battlefield Commander"}) then {
  private _r = fieldlink_tablet_squads getOrDefault [_uid,[]];
  if (count _r >= 6 && {(_r select 4) == _side} && {(_r select 5) == _role}) then {_name = _r select 1 select 0; {{if ((_x select 0) != "") then {_members pushBackUnique (_x select 0);};} forEach _x;} forEach (_r select 1 select 2);};
 };
 if (([_p] call FIELDLINK_FUNC(tablet,slotResolve)) isNotEqualTo []) then {
  {if (group (_x select 1 select 0) == group _p) then {_members pushBackUnique (_x select 0);};} forEach _people;
 };
 _direct set [_uid,+_members];
 if (_branch == "Infantry" && {_role == "Platoon Leader"}) then {
  private _links = fieldlink_tablet_commandPlatoons getOrDefault [str _side+":"+_uid,[]];
  {
   private _leaderId = _x; private _leaderSession = fieldlink_tablet_sessions getOrDefault [_leaderId,[]];
   if ((_leaderSession param [1,sideUnknown]) == _side && {(_leaderSession param [2,""]) == "Squad Leader"} && {(_leaderSession param [3,""]) == "Infantry"}) then {
    _members pushBackUnique _leaderId;
    private _squad = fieldlink_tablet_squads getOrDefault [_leaderId,[]];
    if (count _squad >= 6 && {(_squad select 4) == _side} && {(_squad select 5) == "Squad Leader"}) then {{{if ((_x select 0) != "") then {_members pushBackUnique (_x select 0);};} forEach _x;} forEach (_squad select 1 select 2);};
   };
  } forEach _links;
 };
 if (_branch == "Armor") then {
  {private _c = [_x select 1 select 0] call FIELDLINK_FUNC(tablet,armorContext); if ((_c select 0) == _uid) then {(_direct get _uid) pushBackUnique (_x select 0);}; if ((_c select 0) == _uid || {(_c select 2) == _uid}) then {_members pushBackUnique (_x select 0);};} forEach _people;
  private _r = fieldlink_tablet_armorCrews getOrDefault [_uid,[]]; if (_r isNotEqualTo [] && {(_r select 0) == _side}) then {_name = _r select 2 select 0;};
  _r = fieldlink_tablet_armorPlatoons getOrDefault [_uid,[]]; if (_r isNotEqualTo [] && {(_r select 0) == _side}) then {_name = _r select 1 select 0;};
 };
 if (_branch == "Air") then {
  {private _c = [_x select 1 select 0] call FIELDLINK_FUNC(tablet,airContext); if ((_c select 0) == _uid) then {(_direct get _uid) pushBackUnique (_x select 0);}; if ((_c select 0) == _uid || {(_c select 2) == _uid}) then {_members pushBackUnique (_x select 0);};} forEach _people;
  private _r = fieldlink_tablet_flights getOrDefault [_uid,[]]; if (_r isNotEqualTo [] && {(_r select 0) == _side}) then {_name = _r select 1 select 0;};
  _r = fieldlink_tablet_squadrons getOrDefault [_uid,[]]; if (_r isNotEqualTo [] && {(_r select 0) == _side}) then {_name = _r select 1 select 0;};
 };
 if (_role in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"] && {!(group _p in _managedGroups)}) then {
  _members = _members select {private _id = _x; (_people findIf {(_x select 0) == _id}) >= 0};
  _targets pushBack ["formation:"+_uid,_branch+" / "+_role+" / "+_name,_members,["squad","platoon"] select (_role in ["Platoon Leader","Squadron Commander"]),_branch,_uid];
 };
} forEach _people;
// Explicit OrBat assignments override parentage, never squad membership.
_targets append (_mission select 0);
private _base = +_targets;
{
 private _target = _x; private _leaderId = (_target select 0) select [10];
 private _links = fieldlink_tablet_commandPlatoons getOrDefault [str _side+":"+_leaderId,false];
 if ((_target param [3,""]) == "platoon" && {_links isEqualType []}) then {
  private _members = if (count _target > 6) then {+(_target select 2)} else {+(_direct getOrDefault [_leaderId,[_leaderId]])};
  {
   private _child = _x;
   private _rows = _base select {(_x select 0) == "formation:"+_child && {(_x param [3,""]) == "squad"} && {(_x param [4,""]) == (_target select 4)}};
   if (_rows isNotEqualTo []) then {{_members pushBackUnique _x;} forEach (_rows select 0 select 2);};
  } forEach _links;
  _target set [2,_members];
 };
} forEach (_targets select {(_x select 0) find "formation:" == 0});
_targets
