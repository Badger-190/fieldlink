#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
private _role = _session param [2,""];
private _permissions = ([_unit] call FIELDLINK_FUNC(tablet,access)) select 3;
if (!("squad" in _permissions) || {(_session param [0,objNull]) != _unit}) exitWith {};
if ("unassigned" in _permissions || {"squadManager" in _permissions}) then {if (!(_role == "Battlefield Commander" || {(_session select 3) == "Infantry" && {_role in ["Platoon Leader","Squad Leader"]}})) then {_role = "Squad Leader";};};
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
if (_action == "squadApply" && {([_unit] call FIELDLINK_FUNC(tablet,slotResolve)) isNotEqualTo []}) exitWith {["error","This squad uses Eden slot assignments. Edit its Squad Manager in the mission."] call _reply;};
if (_action == "squadSync") exitWith {
 private _directory = (allPlayers select {_x != _unit && {side group _x == _side} && {getPlayerUID _x != ""} && {!(((fieldlink_tablet_sessions getOrDefault [getPlayerUID _x,[]]) param [2,""]) in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"])}}) apply {[getPlayerUID _x,(name _x) select [0,64],group _x == group _unit,groupId group _x,alive _x]};
 ["squadDirectory",_directory] call _reply;
};
if (count _payload != 2) exitWith {};
_payload params ["_candidate","_token"];
if (!(_token isEqualType "") || {count _token > 100}) exitWith {};
private _roster = [_candidate] call fieldlink_fnc_tablet_squadValidate;
if (_roster isEqualTo []) exitWith {["error","Invalid squad roster."] call _reply;};
private _old = fieldlink_tablet_squads getOrDefault [_uid,[grpNull,[],""]];
if (_token != "" && {(_old select 2) == _token}) exitWith {["squadApplied",[_old select 1,"Squad already applied."]] call _reply;};
if (serverTime-(_unit getVariable ["fieldlink_tablet_squadApplyAt",-10]) < 2) exitWith {["error","Wait a moment before applying the squad again."] call _reply;};
_roster params ["_name","_colors","_teams"];
// Infantry squads/HQ retain Medic and RTO only. BFC controls are branch-independent.
if ((_session select 3) == "Infantry" && {(_session select 2) != "Battlefield Commander"}) then {
 {{if (count _x > 4) then {_x resize 4;};} forEach _x;} forEach _teams;
};
if ((toArray _name findIf {_x > 32}) < 0) then {_name = (((["HQ ","Squad "] select (_role == "Squad Leader")))+name _unit) select [0,32]; _roster set [0,_name];};
private _selected = []; private _jobs = []; private _invalid = false; private _offline = 0;
{
 private _team = _forEachIndex;
 {
  _x params ["_memberUID","_label","_medic","_rto"];
  if (_memberUID != "") then {
   if (_memberUID == _uid) then {_invalid = true;} else {
    private _i = allPlayers findIf {getPlayerUID _x == _memberUID};
    if (_i < 0) then {_offline = _offline+1;} else {
     private _member = allPlayers select _i;
     private _otherSession = fieldlink_tablet_sessions getOrDefault [_memberUID,[]];
     if (([_member] call FIELDLINK_FUNC(tablet,slotResolve)) isNotEqualTo [] || {side group _member != _side} || {(_otherSession param [2,""]) in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"]}) then {_invalid = true;} else {
      _x set [1,(name _member) select [0,64]];
      if (!alive _member) then {_offline = _offline+1;} else {
       _selected pushBack _member; _jobs pushBack [_member,[_colors select _team,_medic,_rto] call fieldlink_fnc_tablet_squadColor,_medic,_rto,_forEachIndex == 0 && {_role == "Squad Leader"},_team];
      };
     };
    };
   };
  };
 } forEach _x;
} forEach _teams;
if (_invalid) exitWith {["error","Choose same-side personnel who are not logged in as another leader. Your leader slot is fixed."] call _reply;};
private _group = _old select 0;
if (isNull _group || {side _group != _side} || {(_group getVariable ["fieldlink_tablet_squadOwner",""]) != _uid}) then {_group = createGroup [_side,true];};
if (isNull _group) exitWith {["error","Cannot create squad: the side group limit may be reached."] call _reply;};
_group setVariable ["fieldlink_tablet_squadOwner",_uid,true];
private _revision = (_group getVariable ["fieldlink_tablet_squadRevision",0])+1;
_group setVariable ["fieldlink_tablet_squadRevision",_revision,true];
// Remove only previously managed members, never unrelated members of a spawn group.
private _oldRoster = _old select 1;
if (_oldRoster isNotEqualTo []) then {
 private _oldIDs = []; {{_oldIDs pushBack (_x select 0);} forEach _x;} forEach (_oldRoster select 2);
 {
  if (_x != _unit && {getPlayerUID _x in _oldIDs} && {!(_x in _selected)}) then {
   [_x] joinSilent grpNull;
   _x setVariable ["fieldlink_tablet_duties",[],true];
   ["color",_x,group _x,"MAIN",-1] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",owner _x];
  };
 } forEach units _group;
};
// Transfer ownership by removing selected identities from other applied rosters.
// A previous leader cannot silently regain them on reconnect.
{
 private _otherUID = _x; private _otherEntry = _y;
 if (_otherUID != _uid) then {
  {private _team = _x; {if ((_x select 0) in (_selected apply {getPlayerUID _x})) then {_team set [_forEachIndex,["","",false,false]];};} forEach _team;} forEach (_otherEntry select 1 select 2);
 };
} forEach fieldlink_tablet_squads;
// Explicit reassignment revokes any prior Armor crew membership.
{private _t = _y select 2; _t set [2,(_t select 2) select {!((_x select 0) in (_selected apply {getPlayerUID _x}))}];} forEach fieldlink_tablet_armorCrews;
([_unit]+_selected) joinSilent _group;
_group setGroupIdGlobal [_name];
if (local _group) then {_group selectLeader _unit;} else {["leader",_unit,_group,"YELLOW",_revision] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",groupOwner _group];};
["color",_unit,_group,"YELLOW",_revision] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",owner _unit];
_unit setVariable ["fieldlink_tablet_duties",[_uid,-1,true,false,false],true];
{
 _x params ["_member","_color","_medic","_rto","_teamLeader","_team"];
 _member setVariable ["fieldlink_tablet_duties",[_uid,_team,_teamLeader,_medic,_rto],true];
 ["color",_member,_group,_color,_revision] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",owner _member];
} forEach _jobs;
fieldlink_tablet_squads set [_uid,[_group,_roster,_token,_role,_side,_session select 2]];
// Engineer duty belongs to this applied roster, not a stale saved assignment.
private _rosterIDs = [_uid]; {{if ((_x select 0) != "") then {_rosterIDs pushBack (_x select 0);};} forEach _x;} forEach (_roster select 2);
private _removeGrants = [];
{if (((_y select 1) == _uid && {!(_x in _rosterIDs)}) || {(_x in _rosterIDs) && {(_y select 1) != _uid}}) then {_removeGrants pushBack _x;};} forEach fieldlink_tablet_engineerDuties;
{fieldlink_tablet_engineerDuties deleteAt _x;} forEach _removeGrants;

_unit setVariable ["fieldlink_tablet_squadApplyAt",serverTime];
["squadApplied",[_roster,format ["Squad applied. %1 member(s) assigned; %2 offline/dead slot(s) retained.",count _selected,_offline]]] call _reply;

// Send changed access immediately to every currently connected tablet session.
{if (!isNull (_y select 0) && {alive (_y select 0)}) then {["permissions",[_y select 0] call fieldlink_fnc_tablet_access] remoteExecCall ["fieldlink_fnc_tablet_response",owner (_y select 0)];};} forEach fieldlink_tablet_sessions;
