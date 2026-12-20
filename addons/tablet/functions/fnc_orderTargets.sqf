#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
private _access = [_unit] call FIELDLINK_FUNC(tablet,access);
private _mode = [_access select 0,_access select 1,_access select 3] call FIELDLINK_FUNC(tablet,orderMode);
private _side = side group _unit; private _uid = getPlayerUID _unit;
private _eligible = allPlayers select {_x != _unit && {alive _x} && {side group _x == _side} && {getPlayerUID _x != ""} && {([_x,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}};
private _targets = [];
if (_mode == "commander") then {
 {private _s = fieldlink_tablet_sessions getOrDefault [getPlayerUID _x,[]];
  if ((_s param [2,""]) in ["Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"]) then {_targets pushBack ["leader:"+getPlayerUID _x,(_s select 3)+" / "+(_s select 2)+" / "+name _x,[_x]];};
 } forEach _eligible;
};
if (_mode == "platoon") then {
 {
  private _session = fieldlink_tablet_sessions getOrDefault [getPlayerUID _x,[]];
  if ((_session param [0,objNull]) == _x && {(_session param [2,""]) == "Squad Leader"} && {(_session param [3,""]) == "Infantry"}) then {_targets pushBack ["leader:"+getPlayerUID _x,groupId group _x+" | "+name _x,[_x]];};
 } forEach _eligible;
};
if (_mode == "squad") then {
 private _members = _eligible select {group _x == group _unit};
 private _entry = fieldlink_tablet_squads getOrDefault [_uid,[]];
 if (count _entry >= 5 && {(_entry select 0) == group _unit} && {(_entry select 4) == _side} && {(_entry param [5,_entry select 3]) == (_access select 0)}) then {
  {
   private _uids = _x apply {_x select 0};
   private _team = _members select {getPlayerUID _x in _uids};
   if (_team isNotEqualTo []) then {_targets pushBack ["team:"+str _forEachIndex,"Fireteam "+str (_forEachIndex+1),_team];};
  } forEach (_entry select 1 select 2);
 };
 {_targets pushBack ["person:"+getPlayerUID _x,name _x,[_x]];} forEach (_members select [0,32]);
};
[_mode,_targets select [0,128]]
