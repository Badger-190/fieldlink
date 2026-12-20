#include "\z\fieldlink\addons\main\script_function.hpp"
private _phaseStarted=diag_tickTime;
call FIELDLINK_FUNC(broadcast,diagnostics);
// Bind interactions from the registered objects without repeatedly searching the world.
if (hasInterface && {!isNull player}) then {
 {[_x] call FIELDLINK_FUNC(broadcast,bind);} forEach (missionNamespace getVariable ["fieldlink_broadcast_stations",[]]);
};
["nearby_actions",_phaseStarted] call FIELDLINK_FUNC(main,timing);
_phaseStarted=diag_tickTime;
if (isServer) then {
 if (scriptDone fieldlink_broadcast_probeHandle && {fieldlink_broadcast_probes isNotEqualTo []}) then {
  private _pair=fieldlink_broadcast_probes deleteAt 0;
  fieldlink_broadcast_probeHandle=_pair spawn {params ["_s","_r"];if (!isNull _s && {!isNull _r}) then {[_s,_r,true] call FIELDLINK_FUNC(broadcast,quality);};};
 };
 private _folder=missionNamespace getVariable ["fieldlink_broadcast_folder",""];
 if (_folder != fieldlink_broadcast_folderApplied) then {
  private _result=FIELDLINK_EXTENSION callExtension ("broadcast folder "+_folder);
  fieldlink_broadcast_libraryError=[_result,""] select (_result=="OK");
  if (_result=="OK" && {fieldlink_broadcast_folderApplied!="__unset__"}) then {
   {_x setVariable ["fieldlink_broadcast_queue",[],true];_x setVariable ["fieldlink_broadcast_track",0,true];_x setVariable ["fieldlink_broadcast_playing",false,true];_x setVariable ["fieldlink_broadcast_visited",[]];_x setVariable ["fieldlink_broadcast_epoch",(_x getVariable ["fieldlink_broadcast_epoch",1])+1];} forEach fieldlink_broadcast_stations;
  };
  fieldlink_broadcast_folderApplied=_folder;
  [{format ["Fieldlink broadcast library setup: %1",_result]}] call FIELDLINK_FUNC(main,rptLog);
 };
 private _remove=[];
 {
  private _stationStarted=diag_tickTime;
  private _object=_x;private _id=_object getVariable ["fieldlink_broadcast_id",0];
  if (isNull _object) then {_remove pushBack _object;continue;};
  private _profile=_object getVariable "fieldlink_broadcast_profile";
  private _enabled=damage _object < 1 && {!([_object] call FIELDLINK_FUNC(main,empDisabled))} && {(_profile select 0) != ""};
  private _duplicate=fieldlink_broadcast_stations findIf {_x != _object && {(_x getVariable ["fieldlink_broadcast_id",0])<_id} && {((_x getVariable ["fieldlink_broadcast_profile",["",0]]) select 0)!=""} && {((_x getVariable "fieldlink_broadcast_profile") select 1)==(_profile select 1)}};
  if (_duplicate>=0) then {_enabled=false;};
  private _op=_object getVariable ["fieldlink_broadcast_operator",objNull];
  private _valid=!isNull _op && {alive _op} && {_op in allPlayers} && {!(_op getVariable ["ACE_isUnconscious",false])} && {serverTime < (_object getVariable ["fieldlink_broadcast_lease",0])} && {_op distance _object <= 5 || {!isNull getAssignedCuratorLogic _op}};
  if (!_valid && {!isNull _op}) then {_object setVariable ["fieldlink_broadcast_operator",objNull,true];_op=objNull;};
  private _micPeer=if (_enabled && {_valid} && {_op distance _object<=5} && {_profile select 4}) then {parseNumber (_op getVariable ["fieldlink_voice_peerId","0"])} else {0};
  private _lastPeer=_object getVariable ["fieldlink_broadcast_micPeer",0];
  if (_lastPeer>0 && {_lastPeer!=_micPeer}) then {FIELDLINK_EXTENSION callExtension format ["broadcast_mic_peer %1 0",_lastPeer];};
  if (_micPeer>0) then {FIELDLINK_EXTENSION callExtension format ["broadcast_mic_peer %1 %2",_micPeer,_id];};
  _object setVariable ["fieldlink_broadcast_micPeer",_micPeer];
  if !(_object getVariable ["fieldlink_broadcast_loaded",false]) then {
   private _total=parseNumber (FIELDLINK_EXTENSION callExtension "broadcast count");
   if (_total>0) then {
    private _titles=[];private _indices=[];
    for "_i" from 0 to ((_total-1) min 4095) step 64 do {_titles append parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast list %1",_i]);_indices append parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["broadcast indices %1",_i]);};
    private _wanted=parseSimpleArray (_object getVariable ["fieldlink_broadcast_playlist","[]"]);private _queue=[];
    {private _at=_titles find _x;if (_at>=0 && {count _queue<128}) then {_queue pushBack [_indices select _at,_titles select _at];};} forEach _wanted;
    if (_queue isNotEqualTo []) then {_object setVariable ["fieldlink_broadcast_queue",_queue,true];_object setVariable ["fieldlink_broadcast_playing",_object getVariable ["fieldlink_broadcast_autoplay",false],true];};
    _object setVariable ["fieldlink_broadcast_loaded",true];
   };
  };
  private _queue=_object getVariable ["fieldlink_broadcast_queue",[]];private _track=_object getVariable ["fieldlink_broadcast_track",0];
  private _epoch=_object getVariable ["fieldlink_broadcast_epoch",1];
  private _playing=_object getVariable ["fieldlink_broadcast_playing",false];
  private _error="";
  if (_queue isNotEqualTo []) then {
   private _key=[_track,_epoch];
   if (_key isNotEqualTo (_object getVariable ["fieldlink_broadcast_selected",[]])) then {
    private _result=FIELDLINK_EXTENSION callExtension format ["broadcast select %1 %2 %3",_id,(_queue select _track) select 0,_epoch];
    if (_result == "OK") then {_object setVariable ["fieldlink_broadcast_selected",_key];} else {_error=_result;};
   };
  };
  FIELDLINK_EXTENSION callExtension format ["broadcast gate %1 %2 %3",_id,parseNumber _enabled,parseNumber (_enabled && {_playing} && {_queue isNotEqualTo []} && {_error == ""})];
  private _raw=FIELDLINK_EXTENSION callExtension format ["broadcast status %1",_id];
  if ((_raw select [0,1]) == "[") then {
   private _status=parseSimpleArray _raw;private _state=_status select 0;private _timing=_status select 1;
   if ((_state select 2) != "") then {_error=_state select 2;};
   if (_enabled && {_playing} && {_queue isNotEqualTo []} && {_state select 1} && {_epoch==(_timing select 2)}) then {
    private _repeat=_object getVariable ["fieldlink_broadcast_repeat",false];private _shuffle=_object getVariable ["fieldlink_broadcast_shuffle",false];
    private _next=[count _queue,_track,_object getVariable ["fieldlink_broadcast_visited",[]],_shuffle,_repeat] call FIELDLINK_FUNC(broadcast,advance);
    if ((_next select 0)>=0) then {
     _object setVariable ["fieldlink_broadcast_track",_next select 0,true];_object setVariable ["fieldlink_broadcast_visited",_next select 1];_object setVariable ["fieldlink_broadcast_epoch",_epoch+1];
    } else {_object setVariable ["fieldlink_broadcast_playing",false,true];_object setVariable ["fieldlink_broadcast_track",0,true];_object setVariable ["fieldlink_broadcast_visited",[]];_object setVariable ["fieldlink_broadcast_epoch",_epoch+1];};
   };
  } else {_error=_raw;};
  private _status=if (!_enabled) then {["Off: configure station, repair damage or wait for EMP recovery","Frequency already used: choose another frequency"] select (_duplicate>=0)} else {if (_error!="") then {_error} else {["Ready for announcements / paused","Broadcasting"] select _playing}};
  if ((_object getVariable ["fieldlink_broadcast_status",""]) != _status) then {
   _object setVariable ["fieldlink_broadcast_status",_status,true];
   [{format ["Fieldlink broadcast status: id=%1 %2",_id,_status]}] call FIELDLINK_FUNC(main,rptLog);
  };
  ["station_update",_stationStarted] call FIELDLINK_FUNC(main,timing);
 } forEach fieldlink_broadcast_stations;
 if (_remove isNotEqualTo []) then {fieldlink_broadcast_stations=fieldlink_broadcast_stations-_remove;publicVariable "fieldlink_broadcast_stations";};
};
["server_update",_phaseStarted] call FIELDLINK_FUNC(main,timing);
if (!hasInterface) exitWith {};
_phaseStarted=diag_tickTime;
disableSerialization;
private _curator=getAssignedCuratorLogic player;
if (!isNull _curator && {!(_curator getVariable ["fieldlink_broadcast_hooked",false])}) then {
 _curator setVariable ["fieldlink_broadcast_hooked",true];
 _curator addEventHandler ["CuratorObjectPlaced",{params ["_curator","_object"];if (typeOf _object=="fieldlink_broadcast_zeus") then {[{[_this] call FIELDLINK_FUNC(broadcast,module);},_object] call CBA_fnc_execNextFrame;};}];
};
private _d=uiNamespace getVariable ["fieldlink_broadcast_display",displayNull];
private _allowed=false;
if (!isNull _d) then {
 private _object=_d getVariable ["object",objNull];
 if (_d getVariable ["receiver",false]) then {
  [player,_object,"claim"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];["refresh",_d] call FIELDLINK_FUNC(broadcast,ui);
 } else {
  [_object,"claim",[],_d getVariable ["page",0]] call FIELDLINK_FUNC(broadcast,request);
  if (diag_tickTime-(_d getVariable ["lastReply",diag_tickTime])>5 && {!(_d getVariable ["timedOut",false])}) then {
   _d setVariable ["timedOut",true];
   _d setVariable ["notice","No reply from the server. Check matching Fieldlink versions and mission remote-execution rules. Retrying..."];
   [{"Fieldlink broadcast panel timed out waiting for server reply."}] call FIELDLINK_FUNC(main,rptLog);
   ["refresh",_d] call FIELDLINK_FUNC(broadcast,ui);
  };
  private _p=_object getVariable ["fieldlink_broadcast_profile",["",100,5000,false,true]];
  _allowed=alive player && {isGameFocused} && {player distance _object<=5} && {(_object getVariable ["fieldlink_broadcast_operator",objNull]) == player} && {_p select 4} && {!([_object] call FIELDLINK_FUNC(main,empDisabled))} && {!(call FIELDLINK_FUNC(radios,arsenalActive))};
 };
};
if (!_allowed) then {fieldlink_broadcast_held=false;};
FIELDLINK_EXTENSION callExtension format ["broadcast_mic %1",parseNumber (_allowed && {fieldlink_broadcast_held})];

["client_panel",_phaseStarted] call FIELDLINK_FUNC(main,timing);
