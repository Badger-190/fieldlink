#include "\z\fieldlink\addons\main\script_function.hpp"
// Invoked only by the authenticated tablet server dispatcher.
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_session param [3,""]) != "Armor" || {!((_session param [2,""]) in ["Vehicle Commander","Crewman","Platoon Leader"])}) exitWith {};
private _role = _session select 2; private _isPlatoon = _role == "Platoon Leader";
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
if (_action == "armorType") then {
 private _record = fieldlink_tablet_armorCrews getOrDefault [_uid,[]];
 if (_role != "Vehicle Commander" || {_record isEqualTo []} || {(_record select 0) != _side} || {!((_payload param [0,""]) in ["Tank","Artillery","Mechanized"])}) exitWith {};
 private _template = +(_record select 2);
 _template set [1,_payload select 0];
 _payload = [_template,format ["type:%1:%2",_uid,diag_tickTime]];
 _action = "armorApply";
};
if (_action == "armorApply") then {
 if (_role == "Crewman" || {count _payload != 2}) exitWith {};
 _payload params ["_candidate","_token"];
 if (!(_token isEqualType "") || {_token == ""} || {count _token > 100}) exitWith {};
 private _template = [_candidate,([24,32] select (_isPlatoon))] call FIELDLINK_FUNC(tablet,armorValidate);
 if (_template isEqualTo []) exitWith {["error","Invalid crew or platoon template."] call _reply;};
 private _store = ([fieldlink_tablet_armorCrews,fieldlink_tablet_armorPlatoons] select (_isPlatoon));
 private _old = _store getOrDefault [_uid,[]];
 if (_old isNotEqualTo [] && {(_old select 0) != _side}) then {_old = [];};
 if (_old isNotEqualTo [] && {(_old select (([4,2] select (_isPlatoon)))) == _token}) exitWith {["armorResult","Already applied."] call _reply;};
 if (serverTime-(_unit getVariable ["fieldlink_tablet_armorApplyAt",-10]) < 2) exitWith {["error","Wait a moment before applying again."] call _reply;};
 _template params ["_name","_type","_members"];
 if ((toArray _name findIf {_x > 32}) < 0) then {_name = (((["Crew ","Platoon "] select (_isPlatoon)))+name _unit) select [0,40]; _template set [0,_name];};
 private _invalid = false; private _selected = [];
 {
  _x params ["_id","_label"];
  if (_id == _uid) then {_invalid = true;};
  if (_isPlatoon) then {
   private _crew = fieldlink_tablet_armorCrews getOrDefault [_id,[]];
   if (_crew isEqualTo [] || {(_crew select 0) != _side} || {(_crew select 2 select 1) != _type}) then {_invalid = true;} else {_x set [1,_crew select 2 select 0];};
  } else {
   private _people = allPlayers select {getPlayerUID _x == _id};
   if (_people isEqualTo []) then {
    // Retain absent identities only if this server already assigned them.
    if (_old isEqualTo [] || {((_old select 2 select 2) findIf {(_x select 0) == _id}) < 0}) then {_invalid = true;};
   } else {
    private _p = _people select 0; private _s = fieldlink_tablet_sessions getOrDefault [_id,[]];
    if (side group _p != _side || {(_s param [2,""]) != "Crewman"} || {(_s param [3,""]) != "Armor"}) then {_invalid = true;} else {_x set [1,(name _p) select [0,64]]; _selected pushBack _p;};
   };
  };
 } forEach _members;
 if (_invalid) exitWith {["error","Choose logged-in same-side Crewmen or matching applied crews. Refresh saved templates before applying."] call _reply;};
 private _ids = _members apply {_x select 0}; private _applied = false;
 if (_isPlatoon) then {
  // Link records only. Never join, rename or select leaders in any engine group.
  {if (_x != _uid && {(_y select 0) == _side}) then {private _t = _y select 1; _t set [2,(_t select 2) select {!((_x select 0) in _ids)}];};} forEach fieldlink_tablet_armorPlatoons;
  fieldlink_tablet_armorPlatoons set [_uid,[_side,_template,_token]]; _applied = true;
 } else {
  private _group = if (_old isEqualTo []) then {grpNull} else {_old select 3};
  if (isNull _group || {side _group != _side}) then {_group = createGroup [_side,true];};
  if (isNull _group) exitWith {["error","Cannot create crew group. Side group limit reached."] call _reply;};
  if (_old isNotEqualTo []) then {
   private _oldIDs = (_old select 2 select 2) apply {_x select 0};
   {if (getPlayerUID _x in _oldIDs && {!(getPlayerUID _x in _ids)}) then {[_x] joinSilent grpNull;};} forEach units _group;
  };
  {if (_x != _uid) then {private _t = _y select 2; _t set [2,(_t select 2) select {!((_x select 0) in _ids)}];};} forEach fieldlink_tablet_armorCrews;
  // Remove stale infantry duties when explicitly transferred to an Armor crew.
  {private _t = _y select 1; {{if ((_x select 0) in (_ids+[_uid])) then {_x set [0,""]; _x set [1,""]; _x set [2,false]; _x set [3,false]; if (count _x > 4) then {_x set [4,""];};};} forEach _x;} forEach (_t select 2);} forEach fieldlink_tablet_squads;
  {fieldlink_tablet_engineerDuties deleteAt _x;} forEach (_ids+[_uid]);
  ([_unit]+_selected) joinSilent _group;
  _group setVariable ["fieldlink_tablet_squadOwner","",true];
  _group setGroupIdGlobal [_name];
  { _x setVariable ["fieldlink_tablet_duties",[],true]; } forEach ([_unit]+_selected);
  if (local _group) then {_group selectLeader _unit;} else {["leader",_unit,_group,"MAIN",-1] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",groupOwner _group];};
  private _vehicle = if (_old isEqualTo []) then {objNull} else {_old select 5};
  fieldlink_tablet_armorCrews set [_uid,[_side,(name _unit) select [0,64],_template,_group,_token,_vehicle]]; _applied = true;
  {if ((_y select 0) == _side && {(_y select 1 select 1) != _type}) then {private _t = _y select 1; _t set [2,(_t select 2) select {(_x select 0) != _uid}];};} forEach fieldlink_tablet_armorPlatoons;
 };
 if (!_applied) exitWith {};
 if (!_isPlatoon && {_old isNotEqualTo []} && {(_old select 2 select 1) != _type}) then {fieldlink_tablet_engineerCrews deleteAt _uid;};
 if (!_isPlatoon && {_type != "Mechanized"}) then {fieldlink_tablet_mechanizedLinks deleteAt _uid;};
 _unit setVariable ["fieldlink_tablet_armorApplyAt",serverTime];
 ["armorResult","Assignments applied."] call _reply;
 {if (!isNull (_y select 0) && {alive (_y select 0)}) then {["permissions",[_y select 0] call FIELDLINK_FUNC(tablet,access)] remoteExecCall ["fieldlink_fnc_tablet_response",owner (_y select 0)];};} forEach fieldlink_tablet_sessions;
};
// Small directory only while an Armor page is open, not a global broadcast.
private _context = [_unit] call FIELDLINK_FUNC(tablet,armorContext);
private _crew = _context select 1; private _platoon = _context select 3;
private _own = if (_isPlatoon) then {if (_platoon isEqualTo []) then {[]} else {_platoon select 1}} else {if (_crew isEqualTo []) then {[]} else {_crew select 2}};
private _directory = [];
if (_isPlatoon) then {
 {if ((_y select 0) == _side) then {_directory pushBack [_x,_y select 2 select 0,_y select 2 select 1,_y select 1];};} forEach fieldlink_tablet_armorCrews;
} else {
 if (_role == "Vehicle Commander") then {{if (_x != _uid && {(_y select 1) == _side} && {(_y select 2) == "Crewman"} && {(_y select 3) == "Armor"}) then {_directory pushBack [_x,(name (_y select 0)) select [0,64],"",groupId group (_y select 0)];};} forEach fieldlink_tablet_sessions;};
};
private _leader = if (_crew isEqualTo []) then {if (_role == "Vehicle Commander") then {name _unit} else {""}} else {_crew select 1};
private _platoonName = if (_platoon isEqualTo []) then {"Unassigned"} else {_platoon select 1 select 0};
["armor",[_uid,str _side,_role,_own,_directory,_leader,_platoonName]] call _reply;
