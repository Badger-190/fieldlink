#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit; private _sideKey = str _side;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_session param [0,objNull]) != _unit || {(_session param [1,sideUnknown]) != _side}) exitWith {};
private _bfc = (_session select 2) == "Battlefield Commander";
private _key = _sideKey+":"+_uid;
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
private _record = fieldlink_tablet_operations getOrDefault [_key,[_key,_sideKey,_uid,name _unit,0,[],["",[],[],[]],-1]];
// Plan records are mission-scoped. Drafts are only ever returned to their owner.
if (_action == "commandSync") exitWith {
 private _plans = [];
 {if ((_y select 1) == _sideKey && {(_y select 5) isNotEqualTo []}) then {_plans pushBack [_x,_y select 3,_y select 4,(_y select 5 select 0),_y select 7,(_y select 5 select 3) apply {_x select 0},(_y select 5 select 3) apply {_x select 1}];};} forEach fieldlink_tablet_operations;
 private _overview = []; private _targets = []; private _sent = []; private _markers = [];
 if ((_session select 2) in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"] && {_payload param [0,false,[true]]}) then {
  _targets = [_unit] call FIELDLINK_FUNC(tablet,commandTargets);
  private _ownFormation = _targets select {(_x select 0) == "formation:"+_uid || {(_x param [5,""]) == _uid}};
  private _allowed = if (_ownFormation isEqualTo []) then {[_uid]} else {_ownFormation select 0 select 2};
  {
   if ((_y select 1) == _side && {_bfc || {_x in _allowed}} && {!isNull (_y select 0)}) then {
    private _person = _y select 0; private _id = _x;
    private _orders = (fieldlink_tablet_orders select {(_x select 1) == _side && {!(_x select 10)} && {((_x select 8) findIf {(_x select 0) == _id && {!((_x select 2) in ["Complete","Unable"])}}) >= 0}}) apply {[_x select 0,_x select 4,_x select 9]};
    private _support = (fieldlink_tablet_supportRecords select {(_x select 1) == _side && {!((_x select 9) in ["Completed","Cancelled","Unable"])} && {(_x select 2) == _id || {(_x select 4) == _id}}}) apply {[_x select 0,_x select 6,_x select 9]};
    private _parent = ""; private _smallest = 1e9;
    {if ((_x select 0) find "formation:" == 0 && {(_x param [5,(_x select 0) select [10]]) != _id} && {_id in (_x select 2)} && {count (_x select 2) < _smallest}) then {_parent = _x param [5,(_x select 0) select [10]];_smallest = count (_x select 2);};} forEach _targets;
    _overview pushBack [_id,name _person,_y select 3,_y select 2,groupId group _person,getPosATL _person,_orders,_support,fieldlink_tablet_commandPlatoons getOrDefault [_sideKey+":"+_id,[]],_parent];
   };
  } forEach fieldlink_tablet_sessions;
  _markers = (fieldlink_tablet_markers select {[_x,_unit,_targets,false] call FIELDLINK_FUNC(tablet,markerVisible)}) apply {[_x select 0,_x select 4,_x select 7]};
  if (!_bfc) then {_targets = _targets select {(_x select 0) == "formation:"+_uid || {(_x param [5,""]) == _uid}};};
  if (_bfc) then {_sent = (fieldlink_tablet_announcements select {(_x select 1) == _sideKey}) apply {[_x select 0,_x select 3,_x select 4,_x select 5,_x select 6,_x select 7]};};
 };
 private _mine = (fieldlink_tablet_announcements select {(_x select 1) == _sideKey && {((_x select 7) findIf {(_x select 0) == _uid}) >= 0}}) apply {[_x select 0,((_x select 7) select {(_x select 0) == _uid}) select 0 select 2]};
 _targets = _targets apply {_x select [0,3]};
 private _state = [_uid,_sideKey,_session select 2,_plans,_overview,_targets,_sent,_mine,_markers];
 private _signature = str _state;
 // Explicit screen entry needs a reply; background polls send only changes.
 if (_signature != (_unit getVariable ["fieldlink_tablet_commandSignature",""]) || {_payload param [1,false,[true]]}) then {
  _unit setVariable ["fieldlink_tablet_commandSignature",_signature];
  {private _slot = _x; private _key = "fieldlink_tablet_commandPart"+str _slot; private _sig = str (_state select _slot);
   if (_sig == (_unit getVariable [_key,""]) && {!(_payload param [1,false,[true]])}) then {_state set [_slot,false];} else {_unit setVariable [_key,_sig];};
  } forEach [3,5,6];
  ["commandState",_state] call _reply;
 };
};
if (_action == "markerShareTargets") exitWith {
 private _marker = _payload param [0,-1,[0]];
 private _targets = [_unit] call FIELDLINK_FUNC(tablet,commandTargets);
 if ((fieldlink_tablet_markers findIf {(_x select 0) == _marker && {[_x,_unit,_targets,false] call FIELDLINK_FUNC(tablet,markerVisible)}}) < 0) exitWith {};
 private _row = (fieldlink_tablet_markers select {(_x select 0) == _marker}) select 0;
 private _allowed = [_unit,_row,_targets] call FIELDLINK_FUNC(tablet,markerShareTargets);
 if (_allowed isEqualTo []) exitWith {["commandResult","Only squad/fireteam leaders may share squad markers onward. Assign the squad to a platoon in OrBat first."] call _reply;};
 ["markerShareTargets",[_marker,_allowed apply {
  private _key = _x select 0; private _s = fieldlink_tablet_sessions getOrDefault [if (_key == "side") then {""} else {_key select [10]},[]];
  private _kind = if (_key == "side") then {"side"} else {_x param [3,["squad","platoon"] select ((_s param [2,""]) in ["Platoon Leader","Squadron Commander"])]};
  private _parts = (_x select 1) splitString "/";
  private _label = _parts select -1;
  private _meta = fieldlink_tablet_orbatNames getOrDefault [_sideKey+":"+(if (_key == "side") then {""} else {_key select [10]}),[]];
  if (_kind == "platoon" && {_meta isNotEqualTo []}) then {_label = _meta select 0;};
  [_key,_label,_kind]
 }]] call _reply;
};
if (_action == "markerShare") exitWith {
 _payload params [["_marker",-1,[0]],["_audience","",[""]]];
 private _targets = [_unit] call FIELDLINK_FUNC(tablet,commandTargets);
 private _at = fieldlink_tablet_markers findIf {(_x select 0) == _marker && {[_x,_unit,_targets,false] call FIELDLINK_FUNC(tablet,markerVisible)}};
 if (_at < 0) exitWith {};
 private _row = fieldlink_tablet_markers select _at;
 private _allowed = [_unit,_row,_targets] call FIELDLINK_FUNC(tablet,markerShareTargets);
 if ((_allowed findIf {(_x select 0) == _audience}) < 0) exitWith {["commandResult","You cannot share this marker with that audience."] call _reply;};
 private _readers = _row param [13,[]]; _readers pushBackUnique _audience;
 _row set [13,_readers]; _row set [10,(_row select 10)+1];
 ["commandResult","Marker shared with the selected audience."] call _reply;
};
if (_action == "planGet") exitWith {
 _payload params [["_id","",[""]],["_draft",false,[true]]];
 if (_draft && {!_bfc || {_id != _key}}) exitWith {};
 private _r = if (_draft) then {_record} else {fieldlink_tablet_operations getOrDefault [_id,[]]};
 if (_r isEqualTo [] || {!([_r select 1,_r select 2,_sideKey,_uid,_bfc,_draft] call FIELDLINK_FUNC(tablet,opsCanRead))}) exitWith {};
 private _plan = _r select ([5,6] select _draft); if (_plan isEqualTo []) exitWith {};
 if (diag_tickTime-(_unit getVariable ["fieldlink_tablet_planDownloadAt",-10]) < 1) exitWith {};
 _unit setVariable ["fieldlink_tablet_planDownloadAt",diag_tickTime];
 private _text = str _plan; private _total = ceil (count _text/6000); private _ticket = format ["%1:%2",diag_tickTime,random 1e6];
 for "_i" from 0 to (_total-1) do {["planChunk",[_uid,_sideKey,_id,_draft,_r select 4,_ticket,_i,_total,_text select [_i*6000,6000]]] call _reply;};
};
if (_action == "planUpload") exitWith {
 if (!_bfc || {count _payload != 5}) exitWith {};
 _payload params ["_token","_index","_total","_text","_base"];
 if (!(_token isEqualType "") || {count _token > 100} || {!(_text isEqualType "")} || {count _text > 6000} || {!(_index isEqualType 0)} || {!(_total isEqualType 0)} || {_total < 1 || {_total > 30}} || {_index < 0 || {_index >= _total} || {_index != floor _index}} || {!(_base isEqualType 0)}) exitWith {};
 private _upload = _unit getVariable ["fieldlink_tablet_planUpload",[]];
 if (_index == 0) then {_upload = [_token,_total,[],diag_tickTime,_base]; _unit setVariable ["fieldlink_tablet_planUpload",_upload];};
 if (count _upload != 5 || {(_upload select 0) != _token} || {(_upload select 1) != _total} || {diag_tickTime-(_upload select 3) > 30}) exitWith {};
 private _chunks = _upload select 2;
 if (_index < count _chunks) exitWith {};
 if (_index != count _chunks) exitWith {};
 _chunks pushBack _text;
 if (count _chunks != _total) exitWith {};
 _unit setVariable ["fieldlink_tablet_planUpload",[]];
 if ((_record select 4) != _base) exitWith {["error","The published plan changed. Reload before saving."] call _reply;};
 private _plan = parseSimpleArray (_chunks joinString "");
 if (!([_plan,worldSize] call FIELDLINK_FUNC(tablet,opsValidate))) exitWith {["error","Plan exceeds limits or contains invalid content."] call _reply;};
 _record set [6,_plan]; _record set [3,name _unit]; fieldlink_tablet_operations set [_key,_record];
 ["planSaved",_token] call _reply;
};
if (_action == "planPublish") exitWith {
 if (!_bfc || {(_payload param [0,-1]) != (_record select 4)}) exitWith {};
 private _plan = _record select 6;
 if ((_plan select 0) == "" || {(_plan select 3) isEqualTo []} || {((_plan select 3) findIf {(_x select 0) == ""}) >= 0}) exitWith {["error","Name the operation and each phase before publishing."] call _reply;};
 _record set [5,parseSimpleArray str _plan]; _record set [4,(_record select 4)+1]; _record set [7,0];
 // Legacy tablet publication replaces all phases; invalidate planner identity metadata.
 _record resize 8;
 fieldlink_tablet_operations set [_key,_record]; ["commandResult","Operation published to your side. Current Phase is Phase 1."] call _reply;
};
if (_action == "planPhase") exitWith {
 if (!_bfc || {count _payload != 3}) exitWith {};
 _payload params ["_id","_revision","_phase"];
 private _r = fieldlink_tablet_operations getOrDefault [_id,[]];
 if (_r isEqualTo [] || {(_r select 1) != _sideKey} || {(_r select 4) != _revision} || {!(_phase isEqualType 0)} || {_phase < 0 || {_phase >= count (_r select 5 select 3)} || {_phase != floor _phase}}) exitWith {};
 _r set [7,_phase]; ["commandResult","Current Phase updated for players following command."] call _reply;
};
if (_action == "announce") exitWith {
 if (!_bfc || {count _payload != 3}) exitWith {};
 _payload params ["_target","_text","_token"];
 if (!(_text isEqualType "") || {count _text < 1 || {count _text > 2000}} || {!(_target isEqualType "")} || {!(_token isEqualType "")} || {count _token > 100}) exitWith {};
 if ((fieldlink_tablet_announcements findIf {(_x select 2) == _uid && {(_x select 8) == _token}}) >= 0) exitWith {["commandResult","Announcement already sent."] call _reply;};
 if (serverTime-(_unit getVariable ["fieldlink_tablet_announcementAt",-10]) < 2) exitWith {["error","Wait two seconds between announcements."] call _reply;};
 private _targets = [_unit] call FIELDLINK_FUNC(tablet,commandTargets); private _i = _targets findIf {(_x select 0) == _target};
 if (_i < 0) exitWith {["error","That audience is no longer available."] call _reply;};
 private _t = _targets select _i; if ((_t select 2) isEqualTo []) exitWith {["error","No logged-in recipients in that audience."] call _reply;};
 _unit setVariable ["fieldlink_tablet_announcementAt",serverTime]; fieldlink_tablet_announcementId = fieldlink_tablet_announcementId+1;
 private _id = fieldlink_tablet_announcementId;
 private _recipients = (_t select 2) apply {private _p = fieldlink_tablet_sessions get _x select 0; [_x,name _p,false]};
 fieldlink_tablet_announcements pushBack [_id,_sideKey,_uid,name _unit,_text,_t select 1,serverTime,_recipients,_token];
 if (count fieldlink_tablet_announcements > 100) then {fieldlink_tablet_announcements deleteAt 0;};
 fieldlink_tablet_alertId = fieldlink_tablet_alertId+1;
 {private _dest = _sideKey+":"+(_x select 0); private _box = fieldlink_tablet_alertBoxes getOrDefault [_dest,[]];
  _box pushBack [fieldlink_tablet_alertId,2,serverTime,name _unit,_t select 1,[],[],"ANNOUNCEMENT",false,[_id,_text]];
  if (count _box > 100) then {_box deleteAt 0;}; fieldlink_tablet_alertBoxes set [_dest,_box];
 } forEach _recipients;
 ["commandResult",format ["Announcement sent to %1 recipients.",count _recipients]] call _reply;
};
if (_action == "announceAck") then {
 private _id = _payload param [0,-1]; private _i = fieldlink_tablet_announcements findIf {(_x select 0) == _id && {(_x select 1) == _sideKey}};
 if (_i >= 0) then {private _r = fieldlink_tablet_announcements select _i select 7; private _j = _r findIf {(_x select 0) == _uid}; if (_j >= 0) then {(_r select _j) set [2,true]; ["commandResult","Announcement acknowledged."] call _reply;};};
};
