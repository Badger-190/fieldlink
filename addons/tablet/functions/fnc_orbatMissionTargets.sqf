#include "\z\fieldlink\addons\main\script_function.hpp"
// Metadata extends ordinary target triples: kind, branch, current leader UID, display members, type.
params ["_side"];
private _targets = [];private _groups = [];
{
 _x params ["_id","_rowSide","_kind","_name","_type","_branch","_ref"];
 if (_rowSide == str _side) then {
  private _g = missionNamespace getVariable [_ref,grpNull];
  if (!(_g isEqualType grpNull)) then {_g = grpNull;};
  if (!isNull _g && {side _g != _side}) then {_g = grpNull;};
  private _members = [];private _recipients = [];private _owner = "";
  if (!isNull _g) then {
   _groups pushBackUnique _g;
   {
    private _uid = getPlayerUID _x;private _s = fieldlink_tablet_sessions getOrDefault [_uid,[]];
    private _valid = _uid != "" && {(_s param [0,objNull]) == _x} && {(_s param [1,sideUnknown]) == _side};
    if (_valid) then {_recipients pushBackUnique _uid;};
    _members pushBack [if (_uid == "") then {netId _x} else {_uid},name _x,if (_valid) then {_s select 2} else {["AI","Not logged in"] select (isPlayer _x)}];
    if (_x == leader _g && {_valid} && {(_s param [3,""]) == _branch}) then {_owner = _uid;};
   } forEach (units _g select {alive _x});
  };
  private _meta = fieldlink_tablet_orbatNames getOrDefault [str _side+":"+_id,[_name,_type]];
  _targets pushBack ["formation:"+_id,_meta select 0,_recipients,_kind,_branch,_owner,_members,_meta select 1];
 };
} forEach (missionNamespace getVariable ["fieldlink_tablet_orbatMission",[]]);
[_targets,_groups]
