#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_object",objNull,[objNull]],["_action","",[""]],["_value",[]],["_page",0,[0]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit} || {isNull _object} || {!alive _unit}) exitWith {};
private _authorized=if (isRemoteExecuted) then {remoteExecutedOwner == owner _unit} else {hasInterface && {_unit == player}};
if (!_authorized) exitWith { [{"Fieldlink broadcast rejected request: invalid sender."}] call FIELDLINK_FUNC(main,rptLog); };
private _requestStarted=diag_tickTime;
private _deliver={
 ["request_"+_action,_requestStarted] call FIELDLINK_FUNC(main,timing);
 if (hasInterface && {_unit == player}) then {_this call FIELDLINK_FUNC(broadcast,response);} else {_this remoteExecCall [FIELDLINK_QFUNC(broadcast,response),owner _unit];};
};
private _reply={params ["_message"];[_object,_message,[],[],0] call _deliver;};
private _curator = getAssignedCuratorLogic _unit;
private _zeus = !isNull _curator && {_object in curatorEditableObjects _curator};
if (!_zeus && {_unit distance _object > 5 && {vehicle _unit != _object}}) exitWith {["Move within five metres of the station."] call _reply;};
if (_action == "tune") exitWith {
 if (!(_value isEqualType 0) || {!finite _value} || {_value != 0 && {_value < 88 || {_value > 108}}}) exitWith {};
 if !(_object in (missionNamespace getVariable ["fieldlink_speaker_objects",[]])) exitWith {};
 if (_zeus || {([_object] call FIELDLINK_FUNC(speaker,controller)) == _unit}) then {
  _object setVariable ["fieldlink_broadcast_tuned",round (_value*10)/10,true];
  _object setVariable ["fieldlink_speaker_source",objNull,true];_object setVariable ["fieldlink_speaker_sourceUid","",true];
  _object setVariable ["fieldlink_speaker_playing",_value > 0,true];
  if (_value == 0) then {FIELDLINK_EXTENSION callExtension format ["broadcast_tune %1 0 0",_object getVariable ["fieldlink_speaker_id",0]];};
  ["Receiver updated."] call _reply;
 } else {["Another player controls this receiver. Claim its music controls first."] call _reply;};
};
if !(_object isKindOf "RuggedTerminal_01_communications_hub_F") exitWith {};
[_object] call FIELDLINK_FUNC(broadcast,register);
if !(_object in fieldlink_broadcast_stations) exitWith {["Eight-station limit reached."] call _reply;};
if (damage _object >= 1 || {[_object] call FIELDLINK_FUNC(main,empDisabled)} || {_unit getVariable ["ACE_isUnconscious",false]}) exitWith {["Station unavailable: damage, EMP or incapacitation."] call _reply;};
private _operator = _object getVariable ["fieldlink_broadcast_operator",objNull];
private _valid = !isNull _operator && {alive _operator} && {_operator in allPlayers} && {!(_operator getVariable ["ACE_isUnconscious",false])} && {serverTime < (_object getVariable ["fieldlink_broadcast_lease",0])} && {_operator distance _object <= 5 || {!isNull getAssignedCuratorLogic _operator}};
if (!_valid) then {_operator=objNull;_object setVariable ["fieldlink_broadcast_operator",objNull,true];};
if (_action == "release") exitWith {if (_operator == _unit) then {_object setVariable ["fieldlink_broadcast_operator",objNull,true];};};
if (_action == "claim" && {isNull _operator || {_operator == _unit}}) then {_operator=_unit;_object setVariable ["fieldlink_broadcast_operator",_unit,true];_object setVariable ["fieldlink_broadcast_lease",serverTime+3];};
private _message = "";
private _changed = false;
if !(_action in ["claim","view"]) then {
 if (_operator != _unit) exitWith {_message="Station is controlled by another player.";};
 if (serverTime-(_unit getVariable ["fieldlink_broadcast_actionAt",-1]) < 0.15) exitWith {_message="Please wait before the next change.";};
 _unit setVariable ["fieldlink_broadcast_actionAt",serverTime];
 _object setVariable ["fieldlink_broadcast_loaded",true];
 private _queue = +(_object getVariable ["fieldlink_broadcast_queue",[]]);private _track = _object getVariable ["fieldlink_broadcast_track",0];
 switch (_action) do {
  case "configure": {
   private _profile = [_value] call FIELDLINK_FUNC(broadcast,profile);
   if (_profile isEqualTo []) exitWith {_message="Use a name (1-48 characters), 88-108 MHz and 100-100000 m range.";};
   if ((fieldlink_broadcast_stations findIf {_x != _object && {((_x getVariable ["fieldlink_broadcast_profile",["",0]]) select 0) != ""} && {((_x getVariable "fieldlink_broadcast_profile") select 1) == (_profile select 1)}}) >= 0) exitWith {_message="That frequency is already assigned to another station.";};
   _object setVariable ["fieldlink_broadcast_profile",_profile,true];_message="Station configured.";_changed=true;
  };
  case "refresh": {
   private _result=FIELDLINK_EXTENSION callExtension "broadcast refresh";
   _message=if (_result=="OK") then {"Refreshing server library. Tracks will appear automatically."} else {"Library refresh failed: "+_result};
   [{format ["Fieldlink broadcast refresh: %1",_result]}] call FIELDLINK_FUNC(main,rptLog);
  };
  case "enqueue": {
   if !(_value isEqualType 0 && {finite _value} && {_value == floor _value} && {_value >= 0}) exitWith {};
   private _allowed=[];private _count=parseNumber (FIELDLINK_EXTENSION callExtension "broadcast count");
   for "_offset" from 0 to ((_count-1) min 4095) step 64 do {_allowed append parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast indices %1",_offset]);};
   if (_value in _allowed && {count _queue < 128}) then {
    private _at=_allowed find _value;private _titles=parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast list %1",64*floor (_at/64)]);
    _queue pushBack [_value,_titles param [_at mod 64,"Track"]];_object setVariable ["fieldlink_broadcast_queue",_queue,true];_changed=true;
   } else {_message="Track unavailable or queue full (128 tracks).";};
  };
  case "remove": {
   if (_value isEqualType 0 && {_value == floor _value} && {_value >= 0} && {_value < count _queue}) then {
    _queue deleteAt _value;if (_value < _track) then {_track=_track-1;};
    _object setVariable ["fieldlink_broadcast_visited",[]];
    _object setVariable ["fieldlink_broadcast_queue",_queue,true];_object setVariable ["fieldlink_broadcast_track",_track min ((count _queue-1) max 0),true];
    _object setVariable ["fieldlink_broadcast_epoch",(_object getVariable ["fieldlink_broadcast_epoch",1])+1];_changed=true;
   };
  };
  case "play": {if (_queue isNotEqualTo []) then {_object setVariable ["fieldlink_broadcast_playing",true,true];_changed=true;};};
  case "pause": {_object setVariable ["fieldlink_broadcast_playing",false,true];_changed=true;};
  case "next";case "previous": {
   if (_queue isNotEqualTo []) then {
    if (_action == "previous") then {_track=(_track-1+count _queue) mod count _queue;_object setVariable ["fieldlink_broadcast_visited",[]];} else {
     private _next=[count _queue,_track,_object getVariable ["fieldlink_broadcast_visited",[]],_object getVariable ["fieldlink_broadcast_shuffle",false],true,true] call FIELDLINK_FUNC(broadcast,advance);
     _track=_next select 0;_object setVariable ["fieldlink_broadcast_visited",_next select 1];
    };
    _object setVariable ["fieldlink_broadcast_track",_track,true];_object setVariable ["fieldlink_broadcast_epoch",(_object getVariable ["fieldlink_broadcast_epoch",1])+1];_changed=true;
   };
  };
  case "repeat";case "shuffle": {private _key="fieldlink_broadcast_"+_action;_object setVariable [_key,!(_object getVariable [_key,false]),true];if (_action=="shuffle") then {_object setVariable ["fieldlink_broadcast_visited",[]];};_changed=true;};
 };
};
if (_changed) then {[{format ["Fieldlink broadcast change: station=%1 action=%2 operator=%3",netId _object,_action,getPlayerUID _unit]}] call FIELDLINK_FUNC(main,rptLog);};
private _count=parseNumber (FIELDLINK_EXTENSION callExtension "broadcast count");if (!finite _page) then {_page=0;};_page=(floor _page max 0) min 63;
private _catalog=parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast list %1",_page*64]);
private _indices=parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast indices %1",_page*64]);
if (_message == "") then {_message=if (_operator == _unit) then {"You control this station. Playback continues when you leave."} else {"In use by "+name _operator};};
if (_count==0) then {
 private _raw=FIELDLINK_EXTENSION callExtension "broadcast catalogStatus";
 private _error=if ((_raw select [0,1])=="[") then {(parseSimpleArray _raw) param [2,""]} else {_raw};
 _message=_message+" "+([_error,"Server library empty or scanning. Configure the server broadcast MP3 folder."] select (_error==""));
};
private _folderError=missionNamespace getVariable ["fieldlink_broadcast_libraryError",""];
if (_folderError!="") then {_message=_message+" Server folder: "+_folderError;};
[_object,_message,_catalog,_indices,_count] call _deliver;
