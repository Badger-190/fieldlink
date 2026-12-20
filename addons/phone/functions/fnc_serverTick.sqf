#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
private _users = allPlayers select {alive _x && {([_x,"Phone"] call FIELDLINK_FUNC(main,deviceItem) != "")}};
private _ids = _users apply {netId _x};
private _directory = [];
{
 private _uid = getPlayerUID _x;
 if (isNil {FIELDLINK_VAR(phone,numbers) get _uid}) then {
  private _number = FIELDLINK_PHONE_RESERVED_NUMBER;
  if (_uid != FIELDLINK_PHONE_RESERVED_UID) then {
   if (FIELDLINK_VAR(phone,nextNumber) == 190) then {FIELDLINK_VAR(phone,nextNumber) = 191;};
   _number = (str (100000+FIELDLINK_VAR(phone,nextNumber))) select [1];
   FIELDLINK_VAR(phone,nextNumber) = FIELDLINK_VAR(phone,nextNumber)+1;
  };
  FIELDLINK_VAR(phone,numbers) set [_uid,_number];
 };
 _directory pushBack [netId _x,name _x,FIELDLINK_VAR(phone,numbers) get _uid];
} forEach _users;
{
 private _id = _x; private _call = FIELDLINK_VAR(phone,calls) getOrDefault [_id,[]];
 if (_call isNotEqualTo []) then {
  _call params ["_phase","_other","_start","_token"];
  private _person = objectFromNetId _id;
  private _elapsed = serverTime-_start;
  if (_phase == "unreachable") then {
   if (_elapsed >= FIELDLINK_PHONE_ANSWER_END+FIELDLINK_PHONE_UNREACHABLE_DURATION || {!(_id in _ids)}) then {FIELDLINK_VAR(phone,calls) deleteAt _id;};
  } else {
   private _peer = objectFromNetId _other;
   if (!(_id in _ids) || {!(_other in _ids)} || {isNull _person} || {isNull _peer} || {!(([_person] call FIELDLINK_FUNC(voice,communication)) select 3)} || {!(([_peer] call FIELDLINK_FUNC(voice,communication)) select 3)}) then {
    [_person,_call] call FIELDLINK_FUNC(phone,missed);
    private _otherCall = FIELDLINK_VAR(phone,calls) getOrDefault [_other,[]];
    if (_otherCall isNotEqualTo [] && {(_otherCall select 3) == _token}) then {[_peer,_otherCall] call FIELDLINK_FUNC(phone,missed); FIELDLINK_VAR(phone,calls) deleteAt _other;};
    FIELDLINK_VAR(phone,calls) deleteAt _id;
   } else {
    if (_phase == "pending" && {_elapsed >= 2}) then {_call set [0,"ring"];};
    if (_phase in ["dial","ring","pending"] && {_elapsed >= FIELDLINK_PHONE_ANSWER_END}) then {
     if (_phase == "dial") then {
      private _recipientCall = FIELDLINK_VAR(phone,calls) getOrDefault [_other,[]];
      if (_recipientCall isNotEqualTo [] && {(_recipientCall select 3) == _token}) then {[_peer,_recipientCall] call FIELDLINK_FUNC(phone,missed); FIELDLINK_VAR(phone,calls) deleteAt _other;};
      _call set [0,"unreachable"];
     };
    };
   };
  };
 };
} forEach keys FIELDLINK_VAR(phone,calls);
private _rings = [];
{
 private _call = FIELDLINK_VAR(phone,calls) getOrDefault [netId _x,[]];
 if (_call isNotEqualTo [] && {(_call select 0) == "ring"}) then {_rings pushBack [_x,_call select 3,(_call select 2)+2,_x getVariable [FIELDLINK_QVAR(phone,prefs),[0,0,3]]];};
 private _visible = if (_call isNotEqualTo [] && {(_call select 0) == "pending"}) then {[]} else {_call};
 private _peer = if (_call isNotEqualTo [] && {(_call select 0) == "active"}) then {owner (objectFromNetId (_call select 1))} else {0};
 if (_peer != (_x getVariable [FIELDLINK_QVAR(phone,sentPeer),-1]) || {diag_tickTime-(_x getVariable [FIELDLINK_QVAR(phone,peerSentAt),-10]) >= 0.5}) then {_x setVariable [FIELDLINK_QVAR(phone,peerSentAt),diag_tickTime];FIELDLINK_EXTENSION callExtension format ["phone_peer %1 %2",owner _x,_peer]; _x setVariable [FIELDLINK_QVAR(phone,sentPeer),_peer];};
 private _rows = FIELDLINK_VAR(phone,missed) getOrDefault [getPlayerUID _x,[]];
 private _packet = [_directory,_visible,FIELDLINK_VAR(phone,numbers) getOrDefault [getPlayerUID _x,"-----"],_peer,"",_rows];
 private _signature = str _packet;
 if (_signature != (_x getVariable [FIELDLINK_QVAR(phone,sentPacket),""]) || {diag_tickTime-(_x getVariable [FIELDLINK_QVAR(phone,sentAt),-10]) >= 1}) then {
  _x setVariable [FIELDLINK_QVAR(phone,sentPacket),_signature]; _x setVariable [FIELDLINK_QVAR(phone,sentAt),diag_tickTime];
  if (hasInterface && {_x isEqualTo player}) then {_packet call FIELDLINK_FUNC(phone,response);} else {_packet remoteExecCall [FIELDLINK_QFUNC(phone,response),_x];};
 };
} forEach allPlayers;
// Every machine, including headless clients, receives authoritative audible sources.
if (_rings isNotEqualTo (missionNamespace getVariable [FIELDLINK_QVAR(phone,publishedRings),[]]) || {diag_tickTime-(missionNamespace getVariable [FIELDLINK_QVAR(phone,ringSyncAt),-10]) >= 1}) then {
 FIELDLINK_VAR(phone,publishedRings) = _rings; FIELDLINK_VAR(phone,ringSyncAt) = diag_tickTime;
 [_rings] remoteExecCall [FIELDLINK_QFUNC(phone,soundSync),0];
};
