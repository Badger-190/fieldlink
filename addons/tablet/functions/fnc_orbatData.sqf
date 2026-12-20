#include "\z\fieldlink\addons\main\script_function.hpp"
// Mission-scoped same-side hierarchy. Formation members come from applied rosters.
params ["_unit"];
private _side = side group _unit; private _sideKey = str _side;
private _targets = [_unit] call FIELDLINK_FUNC(tablet,commandTargets);
private _squads = []; private _platoons = [];
{
 private _id = (_x select 0) select [10]; private _s = fieldlink_tablet_sessions getOrDefault [_id,[]];
 if (count _x > 6 && {(_x select 0) find "formation:" == 0}) then {
  if ((_x select 3) == "squad") then {_squads pushBack [_id,_x select 1,_x select 7,_x select 4,_x select 6];} else {
   _platoons pushBack [_id,_x select 1,_x select 7,_x select 4,[],_x select 2,_x select 5,_x select 6];
  };
 };
 if (count _x <= 6 && {(_x select 0) find "formation:" == 0} && {count _s >= 4}) then {
  _s params ["_leader","_ignored","_role","_branch"];
  private _members = (_x select 2) apply {private _s = fieldlink_tablet_sessions getOrDefault [_x,[]]; [_x,if (count _s > 0) then {name (_s select 0)} else {_x},_s param [2,""]]};
  private _name = (_x select 1); private _type = _branch;
  private _crew = fieldlink_tablet_armorCrews getOrDefault [_id,[]];
  if (count _crew > 2) then {_type = _crew select 2 select 1;};
  if (_role in ["Squad Leader","Vehicle Commander","Flight Commander"]) then {_squads pushBack [_id,_name,_type,_branch,_members];};
  if (_role in ["Platoon Leader","Squadron Commander"]) then {
   private _meta = fieldlink_tablet_orbatNames getOrDefault [_sideKey+":"+_id,[_name,_type]];
   _platoons pushBack [_id,_meta select 0,_meta select 1,_branch,[],_x select 2];
  };
 };
} forEach (_targets select {(_x select 0) find "formation:" == 0});
{
 private _p = _x;
 private _links = fieldlink_tablet_commandPlatoons getOrDefault [_sideKey+":"+(_p select 0),(_squads select {(_x select 0) in (_p select 5)}) apply {_x select 0}];
 _p set [4,_links select {private _id = _x;(_squads findIf {(_x select 0) == _id && {(_x select 3) == (_p select 3)}}) >= 0}];
} forEach _platoons;
private _session = fieldlink_tablet_sessions getOrDefault [getPlayerUID _unit,[]];
[fieldlink_tablet_orbatRevision,getPlayerUID _unit,_session param [2,""],fieldlink_tablet_companies getOrDefault [_sideKey,[]],_platoons,_squads,_sideKey]
