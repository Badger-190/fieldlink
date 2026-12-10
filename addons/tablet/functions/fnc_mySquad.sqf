#include "..\script_component.hpp"
// Called only through the authenticated server endpoint. Never accepts a target group.
params ["_unit"];
private _group = group _unit;
private _ownerUID = _group getVariable ["fieldlink_tablet_squadOwner",""];
private _rows = [];
{
 private _member = _x;
 private _duties = _member getVariable ["fieldlink_tablet_duties",[]];
 private _team = -1; private _teamLeader = false; private _medic = false; private _rto = false;
 if (count _duties == 5 && {_ownerUID != ""} && {(_duties select 0) == _ownerUID}) then {
  _team = _duties select 1; _teamLeader = _duties select 2; _medic = _duties select 3; _rto = _duties select 4;
 };
 private _leader = _member == leader _group;
 _rows pushBack [getPlayerUID _member,(name _member) select [0,64],_team,_leader,_teamLeader,_medic,_rto,assignedTeam _member,_member == _unit,isPlayer _member && {alive _member} && {"fieldlink_tablet" in items _member},alive _member,if (isPlayer _member) then {private _p = ([_member] call FIELDLINK_FUNC(tablet,access)) select 3; if ("artillery" in _p) then {"Artillery"} else {if ("logistics" in _p) then {"Logistics"} else {""}}} else {""}];
} forEach ((units _group select {side group _x == side _group}) select [0,128]);
[groupId _group,getPlayerUID _unit,_rows]
