#include "\z\fieldlink\addons\main\script_function.hpp"
// Authenticated entry only through tablet_server. No client-supplied identity or status.
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _access = [_unit] call FIELDLINK_FUNC(tablet,access);
private _permissions = _access select 3;
private _key = str _side+":"+_uid;
private _specialty = fieldlink_tablet_specialties getOrDefault [_key,""];
private _types = [_permissions,missionNamespace getVariable ["fieldlink_tablet_supportSplit",false],_specialty,missionNamespace getVariable ["fieldlink_tablet_medicMedevac",true]] call FIELDLINK_FUNC(tablet,supportTypes);
private _reply = {params ["_kind","_value"]; [_kind,_value] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
private _error = {params ["_text"]; ["supportError",_text] call _reply;};
if (_action == "supportSync") exitWith {
 private _cursor = _payload param [0,0,[0]];
 private _visible = fieldlink_tablet_supportRecords select {(_x select 1) == _side && {_uid in ([_x select 2,_x select 4]+(_x select 15))}};
 private _changed = (_visible select {(_x select 11) > _cursor}) apply {[_x select 11,_x]}; _changed sort true;
 private _rows = (_changed select [0,1]) apply {private _r = +(_x select 1); _r set [1,str (_r select 1)]; _r set [12,""]; _r};
 private _directory = []; private _approvals = [];
 if (_payload param [1,false,[true]]) then {
  {private _p = _x; if (side group _p == _side) then {
   private _offers = ["CAS","Medevac","Transport","Air Resupply","Ground Resupply","Artillery Fire Mission"] select {[_p,_x] call FIELDLINK_FUNC(tablet,supportProvider)};
   if (_offers isNotEqualTo []) then {private _id = getPlayerUID _p; private _busy = (fieldlink_tablet_supportRecords findIf {(_x select 4) == _id && {(_x select 1) == _side} && {(_x select 9) in ["Accepted","Awaiting Fire Command","En route","On station"]}}) >= 0;
    _directory pushBack [_id,name _p,groupId group _p+(if ((fieldlink_tablet_sessions getOrDefault [_id,[]]) param [3,""] == "Air") then {" | "+(fieldlink_tablet_pilotTypes getOrDefault [str _side+":"+_id,"Aircraft type not selected"])} else {""}),if (isNull objectParent _p) then {"On foot"} else {getText (configOf (vehicle _p) >> "displayName")},_busy,_offers];
   };
  };} forEach allPlayers;
  {private _r = _y; if ((_r select 0) == _side && {(_r select 2) == _uid}) then {_approvals pushBack [_x,_r select 1,_r select 3,_r select 4];};} forEach fieldlink_tablet_specialtyRequests;
 };
 ["support",[_uid,str _side,_rows,_visible apply {_x select 0},_types,_directory,_specialty,_approvals,missionNamespace getVariable ["fieldlink_tablet_supportRealism",false],missionNamespace getVariable ["fieldlink_tablet_supportSplit",false],count _changed > 1,_payload param [1,false,[true]]]] call _reply;
};
if (_action == "supportSpecialty") exitWith {
 _payload params [["_mode","",[""]],["_choice","",[""]]];
 if (_mode in ["choose","request"]) exitWith {
  if (!(missionNamespace getVariable ["fieldlink_tablet_supportSplit",false])) exitWith {["Specialty selection is only used in split mode."] call _error;};
  if (!("rto" in _permissions) || {"unassigned" in _permissions} || {!(_choice in ["JTAC","Forward Observer"])}) exitWith {["RTO assignment required."] call _error;};
  if (_mode == "choose" && {_specialty == ""}) then {fieldlink_tablet_specialties set [_key,_choice];};
  if (_mode == "request" && {_specialty != ""} && {_choice != _specialty}) then {
   private _leader = _access select 4;
   if (_leader == "" || {_leader == _uid}) exitWith {["A current squad leader must approve this change."] call _error;};
   private _oldRequest = fieldlink_tablet_specialtyRequests getOrDefault [_key,[]];
   if (_oldRequest isEqualTo [] || {(_oldRequest select 2) != _leader}) then {
    fieldlink_tablet_specialtyRequests set [_key,[_side,_uid,_leader,name _unit,_choice]];
    [_side,[_leader],name _unit,"Specialty change to "+_choice+" requested",-1,[],_key] call FIELDLINK_FUNC(tablet,supportNotify);
   };
  };
  ["supportResult",[]] call _reply;
 };
 if (_mode in ["approve","decline"]) then {
  private _r = fieldlink_tablet_specialtyRequests getOrDefault [_choice,[]];
  if (_r isEqualTo [] || {(_r select 0) != _side} || {(_r select 2) != _uid} || {!("squad" in _permissions)}) exitWith {["This specialty request is no longer pending for your team."] call _error;};
  private _member = allPlayers select {getPlayerUID _x == (_r select 1) && {side group _x == _side}};
   if (_member isEqualTo [] || {(([_member select 0] call FIELDLINK_FUNC(tablet,access)) select 4) != _uid} || {!("rto" in (([_member select 0] call FIELDLINK_FUNC(tablet,access)) select 3))}) exitWith {["Requester is no longer assigned to your team."] call _error;};
   if (_mode == "approve") then {fieldlink_tablet_specialties set [_choice,_r select 4];};
   fieldlink_tablet_specialtyRequests deleteAt _choice;
   [_side,[_r select 1],name _unit,"Specialty change "+_mode+"d",-1] call FIELDLINK_FUNC(tablet,supportNotify);
  ["supportResult","Specialty change "+_mode+"d."] call _reply;
 };
};
if (_action == "supportSend") exitWith {
 private _realism = missionNamespace getVariable ["fieldlink_tablet_supportRealism",false];
 private _validation = [_payload,worldSize,_realism,true] call FIELDLINK_FUNC(tablet,supportValidate);
 if (_validation != "") exitWith {[_validation] call _error;};
 _payload params ["_type","_provider","_points","_fields","_token"];
 private _duplicate = fieldlink_tablet_supportRecords findIf {(_x select 1) == _side && {(_x select 2) == _uid} && {(_x select 12) == _token}};
 if (_duplicate >= 0) exitWith {["supportSent",fieldlink_tablet_supportRecords select _duplicate select 0] call _reply;};
 if (!(_type in _types)) exitWith {["This support type is not allowed by your current assignment."] call _error;};
 private _targets = allPlayers select {getPlayerUID _x == _provider && {side group _x == _side} && {[_x,_type] call FIELDLINK_FUNC(tablet,supportProvider)}};
 if (_targets isEqualTo []) exitWith {["Provider is no longer eligible or online."] call _error;};
 if (count fieldlink_tablet_supportRecords >= 256) exitWith {["Mission support history is full (256 requests)."] call _error;};
 if (serverTime-(_unit getVariable ["fieldlink_tablet_supportAt",-10]) < 2) exitWith {["Wait before sending another request."] call _error;};
 _unit setVariable ["fieldlink_tablet_supportAt",serverTime];
 fieldlink_tablet_supportRevision = fieldlink_tablet_supportRevision+1;
 private _id = count fieldlink_tablet_supportRecords+1;
 fieldlink_tablet_supportRecords pushBack [_id,_side,_uid,name _unit,_provider,name (_targets select 0),_type,_points,_fields,"Pending",serverTime,fieldlink_tablet_supportRevision,_token,[[serverTime,name _unit,"Submitted",[]]],_realism,[],false];
 [_side,[_provider],name _unit,_type+" requested",_id,_points select 0] call FIELDLINK_FUNC(tablet,supportNotify);
 ["supportSent",_id] call _reply;
};
if (_action != "supportUpdate" || {count _payload != 3}) exitWith {};
_payload params [["_id",-1,[0]],["_operation","",[""]],["_details",[],[[]]]];
if (count _details > 12 || {(_details findIf {!(_x isEqualType "") || {count _x > 500}}) >= 0}) exitWith {["Invalid update."] call _error;};
private _length = 0; {_length = _length+count _x;} forEach _details;
if (_length > 1000) exitWith {["Keep each update under 1000 characters."] call _error;};
private _i = fieldlink_tablet_supportRecords findIf {(_x select 0) == _id && {(_x select 1) == _side}};
if (_i < 0) exitWith {};
private _r = fieldlink_tablet_supportRecords select _i;
private _author = (_r select 2) == _uid;
private _provider = (_r select 4) == _uid && {[_unit,_r select 6] call FIELDLINK_FUNC(tablet,supportProvider)};
if (!_author && {!_provider}) exitWith {};
private _state = _r select 9;
if (_state in ["Completed","Cancelled"]) exitWith {["This request is closed."] call _error;};
private _artillery = (_r select 6) in ["Artillery Fire Mission"];
private _busy = (fieldlink_tablet_supportRecords findIf {(_x select 0) != _id && {(_x select 1) == _side} && {(_x select 4) == _uid} && {(_x select 9) in ["Accepted","Awaiting Fire Command","En route","On station"]}}) >= 0;
private _atCommand = ((_r select 8) findIf {_x isEqualTo ["atCommand","Yes"]}) >= 0;
private _mayRequest = "rto" in _permissions || {"unassigned" in _permissions} || {"medic" in _permissions && {(_r select 6) == "Medevac"}};
private _next = [_state,_operation,_author && {_mayRequest || {_operation in ["cancel","end"]}},_provider,_artillery,_atCommand,_busy] call FIELDLINK_FUNC(tablet,supportTransition);
private _accepted = _next != "";
if (_operation == "reassign" && {_author} && {_mayRequest} && {count _details == 1}) then {
 private _target = allPlayers select {getPlayerUID _x == (_details select 0) && {side group _x == _side} && {[_x,_r select 6] call FIELDLINK_FUNC(tablet,supportProvider)}};
 if (_target isNotEqualTo [] && {(_details select 0) != (_r select 4)}) then {
  (_r select 15) pushBackUnique (_r select 4);
  [_side,[_r select 4],name _unit,"Request reassigned",_id] call FIELDLINK_FUNC(tablet,supportNotify);
  _r set [4,_details select 0]; _r set [5,name (_target select 0)]; _r set [16,false]; _next = "Pending"; _accepted = true;
 };
};
if (_artillery && {_state in ["Accepted","Awaiting Fire Command","En route","On station"]}) then {
 if (_author && {_mayRequest} && {_operation in ["adjust","effect","repeat"]} && {_state != "Awaiting Fire Command"}) then {_accepted = true;};
 if (_provider && {_operation in ["observer","finished","splash","flight"]}) then {_accepted = true;};
};
if (!_accepted) exitWith {["That update is not available in the current request state."] call _error;};
if (count (_r select 13) >= 64 && {!(_operation in ["cancel","end","unable","complete"])}) exitWith {["Update history limit reached. You can still close the mission."] call _error;};
if (_next != "") then {_r set [9,_next];};
(_r select 13) pushBack [serverTime,name _unit,_operation,_details];
fieldlink_tablet_supportRevision = fieldlink_tablet_supportRevision+1; _r set [11,fieldlink_tablet_supportRevision];
[_side,[_r select 2,_r select 4]-[_uid],name _unit,(_r select 6)+": "+_operation,_id] call FIELDLINK_FUNC(tablet,supportNotify);
["supportResult",[]] call _reply;
