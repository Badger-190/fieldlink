#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull],["_action","tick"],["_target",""]];
if (!isServer) exitWith {};
if (_action != "tick") exitWith {
 if (isNull _unit || {!isPlayer _unit}) exitWith {};
 private _host = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player};
 if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
 private _rateKey = [FIELDLINK_QVAR(phone,lastRequest),FIELDLINK_QVAR(phone,lastSettings)] select (_action == "settings");
 if (_action != "end" && {diag_tickTime-(_unit getVariable [_rateKey,-1]) < .1}) exitWith {};
 _unit setVariable [_rateKey,diag_tickTime];
 private _id = netId _unit;
 private _current = FIELDLINK_VAR(phone,calls) getOrDefault [_id,[]];
 if (_action == "settings") exitWith {
  private _prefs = [_target] call FIELDLINK_FUNC(phone,prefs);
  _unit setVariable [FIELDLINK_QVAR(phone,prefs),_prefs];
 };
 if (_action == "end") exitWith {
  if (_current isNotEqualTo []) then {
   if ((_current select 0) == "ring") then {[_unit,_current] call FIELDLINK_FUNC(phone,missed);};
   private _other = _current select 1;
   private _otherCall = FIELDLINK_VAR(phone,calls) getOrDefault [_other,[]];
   if (_otherCall isNotEqualTo [] && {(_otherCall select 3) == (_current select 3)}) then {
    [objectFromNetId _other,_otherCall] call FIELDLINK_FUNC(phone,missed);
    FIELDLINK_VAR(phone,calls) deleteAt _other;
   };
   FIELDLINK_VAR(phone,calls) deleteAt _id;
  };
  call FIELDLINK_FUNC(phone,serverTick);
 };
 if (!alive _unit || {([_unit,"Phone"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {!(([_unit] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {};
 if (_action == "callback") then {
  private _rows = FIELDLINK_VAR(phone,missed) getOrDefault [getPlayerUID _unit,[]];
  private _row = _rows findIf {(_x select 0) isEqualTo _target};
  if (_row >= 0) then {private _uid = (_rows select _row) select 1; private _match = allPlayers findIf {getPlayerUID _x == _uid}; _target = if (_match >= 0) then {netId (allPlayers select _match)} else {""}; _action = "call";};
 };
 if (_action == "call" && {_current isEqualTo []} && {_target isEqualType ""}) then {
  private _other = objectFromNetId _target;
  FIELDLINK_VAR(phone,nextCall) = FIELDLINK_VAR(phone,nextCall)+1;
  private _token = FIELDLINK_VAR(phone,nextCall);
  if (!isNull _other && {_other != _unit} && {isPlayer _other} && {alive _other} && {([_other,"Phone"] call FIELDLINK_FUNC(main,deviceItem) != "")} && {([_other] call FIELDLINK_FUNC(voice,communication)) select 3} && {isNil {FIELDLINK_VAR(phone,calls) get _target}}) then {
   FIELDLINK_VAR(phone,calls) set [_id,["dial",_target,serverTime,_token,getPlayerUID _other,name _other]];
   FIELDLINK_VAR(phone,calls) set [_target,["pending",_id,serverTime,_token,getPlayerUID _unit,name _unit]];
  } else {
   FIELDLINK_VAR(phone,calls) set [_id,["unreachable","",serverTime-FIELDLINK_PHONE_ANSWER_END,_token,"","Unavailable"]];
  };
 };
 if (_action == "accept" && {_current isNotEqualTo []} && {(_current select 0) == "ring"} && {serverTime-(_current select 2) < FIELDLINK_PHONE_ANSWER_END}) then {
  private _other = _current select 1;
  private _otherCall = FIELDLINK_VAR(phone,calls) getOrDefault [_other,[]];
  if (_otherCall isNotEqualTo [] && {(_otherCall select 0) == "dial"} && {(_otherCall select 3) == (_current select 3)}) then {
   _current set [0,"active"]; _otherCall set [0,"active"];
  };
 };
 call FIELDLINK_FUNC(phone,serverTick);
};
if (isRemoteExecuted) exitWith {};
call FIELDLINK_FUNC(phone,serverTick);
