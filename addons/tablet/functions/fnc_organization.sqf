#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_session param [0,objNull]) != _unit) exitWith {};
private _role = _session select 2; private _branch = _session select 3;
private _access = [_unit] call FIELDLINK_FUNC(tablet,access);
private _permissions = _access select 3;
private _reply = {params ["_kind","_value"]; [_kind,_value] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
private _crew = fieldlink_tablet_armorCrews getOrDefault [_uid,[]];
private _roster = fieldlink_tablet_squads getOrDefault [_uid,[]];
private _manageRoster = "squad" in _permissions && {count _roster >= 6} && {(_roster select 4) == _side} && {(_roster select 5) == _role};
private _manageCrew = _branch == "Armor" && {_role == "Vehicle Commander"} && {_crew isNotEqualTo []} && {(_crew select 0) == _side};
private _attach = _branch == "Infantry" && {_role == "Squad Leader"} && {_manageRoster};
private _personnel = [];
private _manageEngineers = _manageRoster && {_role in ["Battlefield Commander","Platoon Leader"]};
if (_manageEngineers) then {
 _personnel pushBack [_uid,name _unit];
 {{if ((_x select 0) != "") then {_personnel pushBack [_x select 0,_x select 1];};} forEach _x;} forEach (_roster select 1 select 2);
};
if (_action == "orgUpdate") then {
 if (count _payload != 2) exitWith {};
 _payload params ["_op","_value"];
 switch (_op) do {
  case "airApply": {
   if (_branch != "Air" || {!(_role in ["Flight Commander","Squadron Commander"])}) exitWith {};
   if (!(_value isEqualType []) || {count _value != 2} || {!((_value select 1) isEqualType "")} || {count (_value select 1) > 100} || {(_value select 1) == ""}) exitWith {};
   private _token = _value select 1; private _tokenKey = _uid+":"+_role;
   private _tokens = fieldlink_tablet_orgTokens getOrDefault [_tokenKey,[]];
   if (_token in _tokens) exitWith {["orgApplied","Assignments already applied."] call _reply;};
   private _template = [_value select 0] call FIELDLINK_FUNC(tablet,airValidate);
   if (_template isEqualTo []) exitWith {["error","Invalid flight or squadron roster."] call _reply;};
   private _squadron = _role == "Squadron Commander";
   private _store = ([fieldlink_tablet_flights,fieldlink_tablet_squadrons] select (_squadron));
   private _old = _store getOrDefault [_uid,[]];
   if (_old isNotEqualTo [] && {(_old select 0) != _side}) then {_old = [];};
   private _invalid = false;
   {
    _x params ["_id","_label"];
    if (_id == _uid) then {_invalid = true;};
    if (_squadron) then {
     private _f = fieldlink_tablet_flights getOrDefault [_id,[]];
     if (_f isEqualTo [] || {(_f select 0) != _side}) then {_invalid = true;} else {_x set [1,_f select 1 select 0];};
    } else {
     private _s = fieldlink_tablet_sessions getOrDefault [_id,[]];
     if (_s isEqualTo []) then {
      if (_old isEqualTo [] || {((_old select 1 select 1) findIf {(_x select 0) == _id}) < 0}) then {_invalid = true;};
     } else {
      if ((_s select 1) != _side || {(_s select 3) != "Air"} || {(_s select 2) != "Pilot"}) then {_invalid = true;} else {_x set [1,(name (_s select 0)) select [0,64]];};
     };
    };
   } forEach (_template select 1);
   if (_invalid) exitWith {["error","Select same-side Pilots or applied flights. New pilots must be logged in."] call _reply;};
   if ((toArray (_template select 0) findIf {_x > 32}) < 0) then {_template set [0,(((["Flight ","Squadron "] select (_squadron)))+name _unit) select [0,40]];};
   private _ids = (_template select 1) apply {_x select 0};
   // Single membership, stable identities, no Arma group mutations.
   {if (_x != _uid && {(_y select 0) == _side}) then {private _t = _y select 1; _t set [1,(_t select 1) select {!((_x select 0) in _ids)}];};} forEach _store;
   _store set [_uid,[_side,_template]];
   _tokens pushBack _token; if (count _tokens > 8) then {_tokens deleteAt 0;}; fieldlink_tablet_orgTokens set [_tokenKey,_tokens];
   ["orgApplied","Assignments applied without changing Arma groups."] call _reply;
  };
  case "pilotType": {
   if (_branch == "Air" && {_role in ["Pilot","Flight Commander","Squadron Commander"]} && {_value in ["Fixed Wing","Rotary"]}) then {fieldlink_tablet_pilotTypes set [str _side+":"+_uid,_value];};
  };
  case "services": {
   if (!([_unit] call FIELDLINK_FUNC(tablet,engineerEligible)) || {!(_value isEqualType [])} || {count _value > 4} || {(_value findIf {!(_x in ["Repair","Rearm","Recovery","Refuel"])}) >= 0} || {count (_value arrayIntersect _value) != count _value}) exitWith {};
   fieldlink_tablet_engineerServices set [str _side+":"+_uid,+_value];
  };
  case "engineerDuty": {
   if (!_manageEngineers || {!(_value isEqualType [])} || {count _value != 2}) exitWith {};
   _value params ["_id","_enabled"];
   if (!(_id isEqualType "") || {!(_enabled isEqualType true)} || {(_personnel findIf {(_x select 0) == _id}) < 0}) exitWith {};
   if (_enabled) then {fieldlink_tablet_engineerDuties set [_id,[_side,_uid]];} else {private _grant = fieldlink_tablet_engineerDuties getOrDefault [_id,[]]; if (_grant isNotEqualTo [] && {(_grant select 1) == _uid}) then {fieldlink_tablet_engineerDuties deleteAt _id;};};
  };
  case "crewEngineer": {if (_manageCrew && {_value isEqualType true}) then {fieldlink_tablet_engineerCrews set [_uid,_value];};};
  case "attach": {
   if (!_attach || {!(_value isEqualType "")}) exitWith {};
   private _c = fieldlink_tablet_armorCrews getOrDefault [_value,[]];
   if (_c isEqualTo [] || {(_c select 0) != _side} || {(_c select 2 select 1) != "Mechanized"}) exitWith {["error","Only same-side Mechanized crews can attach."] call _reply;};
   private _count = 0; {if ((_y select 0) == _side && {(_y select 1) == _uid}) then {_count = _count+1;};} forEach fieldlink_tablet_mechanizedLinks;
   if (_count >= 8) exitWith {["error","Maximum eight attached crews per squad."] call _reply;};
   fieldlink_tablet_mechanizedLinks set [_value,[_side,_uid]];
  };
  case "detach": {
   if (!(_value isEqualType "")) exitWith {};
   private _link = fieldlink_tablet_mechanizedLinks getOrDefault [_value,[]];
   if (_link isNotEqualTo [] && {(_link select 0) == _side} && {(_attach && {(_link select 1) == _uid}) || {_manageCrew && {_value == _uid}}}) then {fieldlink_tablet_mechanizedLinks deleteAt _value;};
  };
 };
 {if (!isNull (_y select 0) && {alive (_y select 0)}) then {["permissions",[_y select 0] call FIELDLINK_FUNC(tablet,access)] remoteExecCall ["fieldlink_fnc_tablet_response",owner (_y select 0)];};} forEach fieldlink_tablet_sessions;
};
private _ctx = if (_branch == "Air") then {[_unit] call FIELDLINK_FUNC(tablet,airContext)} else {["",[],"",[]]};
private _airOwn = []; private _directory = [];
if (_branch == "Air" && {_role == "Flight Commander"}) then {
 if ((_ctx select 1) isNotEqualTo []) then {_airOwn = _ctx select 1 select 1;};
 {if ((_y select 1) == _side && {(_y select 3) == "Air"} && {(_y select 2) == "Pilot"}) then {_directory pushBack [_x,(name (_y select 0)) select [0,64],fieldlink_tablet_pilotTypes getOrDefault [str _side+":"+_x,"Not selected"]];};} forEach fieldlink_tablet_sessions;
};
if (_branch == "Air" && {_role == "Squadron Commander"}) then {
 if ((_ctx select 3) isNotEqualTo []) then {_airOwn = _ctx select 3 select 1;};
 {if ((_y select 0) == _side) then {_directory pushBack [_x,_y select 1 select 0,"Flight"] ;};} forEach fieldlink_tablet_flights;
};
private _flightPublic = []; private _squadronName = "Unassigned";
if ((_ctx select 1) isNotEqualTo []) then {
 private _f = _ctx select 1; private _leader = fieldlink_tablet_sessions getOrDefault [_ctx select 0,[]];
 private _leaderName = if (_leader isEqualTo []) then {"Flight Commander (offline)"} else {name (_leader select 0)};
 _flightPublic = [_f select 1 select 0,[_ctx select 0,_leaderName]];
 private _rows = ([_flightPublic select 1]+(_f select 1 select 1)) apply {[_x select 0,_x select 1,fieldlink_tablet_pilotTypes getOrDefault [str _side+":"+(_x select 0),"Not selected"]]};
 _flightPublic set [1,_rows];
};
if ((_ctx select 3) isNotEqualTo []) then {_squadronName = _ctx select 3 select 1 select 0;};
private _people = _personnel apply {private _grant = fieldlink_tablet_engineerDuties getOrDefault [_x select 0,[]]; [_x select 0,_x select 1,_grant isNotEqualTo [] && {(_grant select 0) == _side} && {(_grant select 1) == _uid}]};
private _mechanized = []; private _links = [];
if (_attach) then {{if ((_y select 0) == _side && {(_y select 2 select 1) == "Mechanized"}) then {_mechanized pushBack [_x,_y select 2 select 0];};} forEach fieldlink_tablet_armorCrews;};
{
 if ((_y select 0) == _side && {(_attach && {(_y select 1) == _uid}) || {_manageCrew && {_x == _uid}}}) then {
  private _c = fieldlink_tablet_armorCrews getOrDefault [_x,[]]; private _r = fieldlink_tablet_squads getOrDefault [_y select 1,[]];
  _links pushBack [_x,if (_c isEqualTo []) then {"Unavailable crew"} else {_c select 2 select 0},if (_r isEqualTo []) then {"Unavailable squad"} else {_r select 1 select 0}];
 };
} forEach fieldlink_tablet_mechanizedLinks;
["organization",[_uid,str _side,_role,_airOwn,_directory,_flightPublic,_squadronName,fieldlink_tablet_pilotTypes getOrDefault [str _side+":"+_uid,""],fieldlink_tablet_engineerServices getOrDefault [str _side+":"+_uid,[]],[_unit] call FIELDLINK_FUNC(tablet,engineerEligible),_people,_manageCrew,fieldlink_tablet_engineerCrews getOrDefault [_uid,false],_mechanized,_links,_attach]] call _reply;
