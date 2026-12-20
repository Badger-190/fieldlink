#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only after server ownership, equipment and role/session checks.
params ["_unit","_action","_payload"];
if (!isServer || {isNull _unit} || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit;
if ((fieldlink_tablet_sessions getOrDefault [_uid,[]]) isEqualTo []) exitWith {};
private _side = side group _unit;
private _key = str _side+":"+_uid;
private _reply = {params ["_kind","_value"]; [_kind,_value] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
private _peers = allPlayers select {side group _x == _side && {getPlayerUID _x != ""} && {([_x,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}};
if (_action == "mailSync") exitWith {
 private _cursor = _payload param [0,0,[0]];
 private _directory = [];
 if (_payload param [1,false,[true]]) then {
  _directory pushBack ["side","", "Side network"];
  private _groups = [];
  {
   private _g = group _x; private _gkey = str _g;
   if (!(_gkey in _groups)) then {_groups pushBack _gkey; _directory pushBack ["squad",_gkey,"Squad: "+groupId _g];};
   if (_x != _unit) then {_directory pushBack ["player",getPlayerUID _x,name _x];};
  } forEach _peers;
 };
 private _rows = (fieldlink_tablet_mailboxes getOrDefault [_key,[]]) select {(_x select 0) > _cursor};
 ["mail",[_rows select [0,10],_directory,_uid,str _side]] call _reply;
};
if (!([_payload] call fieldlink_fnc_tablet_mailValidate)) exitWith {["mailError","Invalid message (maximum 500 characters)."] call _reply;};
_payload params ["_type","_target","_text","_attach","_token"];
private _tokens = fieldlink_tablet_mailTokens getOrDefault [_key,[]];
if (_token in _tokens) exitWith {["mailSent",_token] call _reply;};
if (serverTime-(_unit getVariable ["fieldlink_tablet_lastMail",-10]) < 1) exitWith {["mailError","Wait a moment before sending another message."] call _reply;};
private _recipients = _peers select {
 switch (_type) do {
  case "player": {getPlayerUID _x == _target};
  case "squad": {str group _x == _target};
  default {true};
 }
};
if (_recipients isEqualTo []) exitWith {["mailError","Recipient is no longer available on your side."] call _reply;};
private _label = switch (_type) do {case "player": {name (_recipients select 0)}; case "squad": {groupId group (_recipients select 0)}; default {"Side network"};};
_unit setVariable ["fieldlink_tablet_lastMail",serverTime];
fieldlink_tablet_mailId = fieldlink_tablet_mailId+1;
// id, scope, target, target label, sender UID/name, mission time, text, optional position
private _row = [fieldlink_tablet_mailId,_type,_target,_label,_uid,name _unit,serverTime,_text,if (_attach) then {getPosATL _unit} else {[]}];
_recipients pushBackUnique _unit;
{
 private _dest = str _side+":"+getPlayerUID _x;
 private _box = fieldlink_tablet_mailboxes getOrDefault [_dest,[]];
 _box pushBack _row;
 if (count _box > 100) then {_box deleteAt 0;};
 fieldlink_tablet_mailboxes set [_dest,_box];
} forEach _recipients;
_tokens pushBack _token; if (count _tokens > 100) then {_tokens deleteAt 0;};
fieldlink_tablet_mailTokens set [_key,_tokens];
["mailSent",_token] call _reply;
