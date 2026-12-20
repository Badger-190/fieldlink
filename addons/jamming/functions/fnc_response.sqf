#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_kind","_data"];
switch (_kind) do {
 case "intelFound": {["intelAdded",[_data select 0,""]] call BIS_fnc_showNotification;};
 case "intelAudio": {["response",_data] call fieldlink_fnc_jamming_intelAudio;};
 case "moveBegin": {["begin",_data] call fieldlink_fnc_jamming_move;};
 case "moveEnd": {_data params ["_obj","_token","_message"];["end",[_token]] call fieldlink_fnc_jamming_move;systemChat _message;};
 case "intelEditor": {
  _data spawn {
   params ["_target","_title","_contents","_audio","_files"];
   sleep 0.2;
   private _until = diag_tickTime+3;
   waitUntil {sleep 0.05;!isNull findDisplay 312 || {diag_tickTime >= _until}};
   if (isNull _target || {isNull findDisplay 312} || {isNull getAssignedCuratorLogic player}) exitWith {systemChat "Fieldlink: return to Zeus and place Attach Communication Intel again.";};
   uiNamespace setVariable ["fieldlink_hacking_intelEdit",[_target,_title,_contents,_audio,_files]];
   (findDisplay 312) createDisplay "fieldlink_intel_dialog";
  };
 };
 case "intelRecords": {
  if (isNull player) exitWith {};
  if (!(player diarySubjectExists "fieldlink_intel")) then {
   player createDiarySubject ["fieldlink_intel","Communication Intel"];
   fieldlink_hacking_diary = createHashMap;
  };
  if (isNil "fieldlink_hacking_diary") then {fieldlink_hacking_diary = createHashMap;};
  {
   _x params ["_id","_title","_body",["_hasAudio",false]];
   if (_hasAudio) then {
    _body = _body + format ["<br/><br/><execute expression=""['play','%1'] call fieldlink_fnc_jamming_intelAudio"">Play recording</execute> | <execute expression=""['stop'] call fieldlink_fnc_jamming_intelAudio"">Stop</execute>",_id];
   };
   if (_id in fieldlink_hacking_diary) then {
    player setDiaryRecordText [["fieldlink_intel",fieldlink_hacking_diary get _id],[_title,_body]];
   } else {
    fieldlink_hacking_diary set [_id,player createDiaryRecord ["fieldlink_intel",[_title,_body]]];
   };
  } forEach _data;
 };
 case "hackBoard": {
  if (!(missionNamespace getVariable ["fieldlink_jamming_hackView",false]) || {(_data select 0) isNotEqualTo (missionNamespace getVariable ["fieldlink_jamming_hackTarget",objNull])}) exitWith {["hackCancel",_data select 0] call fieldlink_fnc_jamming_request;};
  fieldlink_jamming_hackBoard = _data;fieldlink_hacking_goal = _data param [5,"jammer"];
 };
 case "hackEnd": {
  if ((_data param [2,objNull]) isNotEqualTo (missionNamespace getVariable ["fieldlink_jamming_hackTarget",objNull])) exitWith {};
  private _active = missionNamespace getVariable ["fieldlink_jamming_hackBoard",[]];
  if (count _active >= 9 && {count _data > 5} && {(_data select 5) isNotEqualTo (_active select 1)}) exitWith {};
  fieldlink_jamming_hackBoard = [];fieldlink_jamming_retryAt = _data select 1;
  fieldlink_jamming_hackResult = if (_data param [4,""] == "cancel") then {"cancel"} else {["failed","success"] select (_data select 0)};
  fieldlink_hacking_goal = _data param [3,missionNamespace getVariable ["fieldlink_hacking_goal","jammer"]];
 };

 case "notice": {systemChat ("Fieldlink: "+_data);};
 case "scan": {
  fieldlink_jamming_reading = _data;
  {if (!isNull _x) then {[_x] call fieldlink_fnc_jamming_detectDraw;};} forEach [findDisplay 15550,uiNamespace getVariable ["fieldlink_jamming_hud",displayNull]];
 };
 case "open": {
  _data spawn {
   params ["_object","_ready","_state",["_curatorPanel",false]];
   waitUntil {sleep 0.1;serverTime >= _ready || {isNull _object}};
   // Server response contains the authoritative initial state; replication can arrive later.
   if (_curatorPanel && {!isNull _object}) then {_object setVariable ["fieldlink_jamming_state",_state];};
   private _zeus = _curatorPanel && {!isNull findDisplay 312} && {!isNull getAssignedCuratorLogic player};
   if (isNull _object || {!_zeus && {!([player,_object] call fieldlink_fnc_jamming_access)}} || {!((_object getVariable ["fieldlink_jamming_state",[false]]) select 0)}) exitWith {};
   uiNamespace setVariable ["fieldlink_jamming_curatorPanel",_zeus];
   uiNamespace setVariable ["fieldlink_jamming_object",_object];uiNamespace setVariable ["fieldlink_jamming_openState",_state];if (!isNull findDisplay 312) then {(findDisplay 312) createDisplay "fieldlink_jamming_dialog";} else {createDialog "fieldlink_jamming_dialog";};
  };
 };
};
