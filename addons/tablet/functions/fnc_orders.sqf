#include "\z\fieldlink\addons\main\script_function.hpp"
// Only reached through authenticated tablet server dispatcher.
params [["_unit",objNull,[objNull]],["_action","",[""]],["_payload",[],[[]]]];
if (!isServer || {!isRemoteExecuted} || {isNull _unit} || {remoteExecutedOwner != owner _unit} || {!alive _unit} || {!isPlayer _unit} || {([_unit,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_session param [0,objNull]) != _unit || {(_session param [1,sideUnknown]) != _side}) exitWith {};
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
if (_action == "orderSync") exitWith {
 private _cursor = _payload param [0,0,[0]];
 private _visible = fieldlink_tablet_orders select {[_x,_uid,_side] call FIELDLINK_FUNC(tablet,orderVisible) || {(_session select 2) == "Battlefield Commander" && {(_x select 1) == _side}}};
 // Revision order prevents skipping older records whose status changes later.
 private _changed = (_visible select {(_x select 11) > _cursor}) apply {[_x select 11,_x]}; _changed sort true;
 private _rows = (_changed select [0,1]) apply {private _r = _x select 1; [_r select 0,_r select 2,_r select 3,_r select 4,_r select 5,_r select 6,_r select 7,_r select 8,_r select 9,_r select 10,_r select 11,_r param [13,[]],[_r,_uid,_session select 2,_side] call FIELDLINK_FUNC(tablet,orderCanShare)]};
 private _targets = ["",[]];
 if (_payload param [1,false,[true]]) then {_targets = [_unit] call FIELDLINK_FUNC(tablet,orderTargets);};
 ["orders",[_uid,str _side,_rows,_visible apply {_x select 0},_targets select 0,(_targets select 1) apply {[_x select 0,_x select 1]},_payload param [1,false,[true]],count _changed > 1]] call _reply;
};
if (_action == "orderSend") exitWith {
 if (!([_payload select [0,5],worldSize] call FIELDLINK_FUNC(tablet,orderValidate))) exitWith {["orderError","Invalid order. Pick a map location and keep instructions under 500 characters."] call _reply;};
 _payload params ["_type","_key","_text","_pos","_token"];
 private _routes = _payload param [5,[],[[]]];
 if (count _routes > 16 || {(_routes findIf {!([_x,worldSize] call FIELDLINK_FUNC(tablet,drawingValidate))}) >= 0}) exitWith {["orderError","Invalid order drawing."] call _reply;};
 private _duplicate = fieldlink_tablet_orders findIf {(_x select 1) == _side && {(_x select 2) == _uid} && {(_x select 12) == _token}};
 if (_duplicate >= 0) exitWith {["orderSent",[_token,fieldlink_tablet_orders select _duplicate select 0]] call _reply;};
 private _targets = [_unit] call FIELDLINK_FUNC(tablet,orderTargets);
 private _index = (_targets select 1) findIf {(_x select 0) == _key};
 if (_index < 0) exitWith {["orderError","Recipient or command permission is no longer available."] call _reply;};
 if (_text != "" && {(_targets select 0) != "platoon"}) exitWith {["orderError","Written instructions are available to Platoon Leaders."] call _reply;};
 if (serverTime-(_unit getVariable ["fieldlink_tablet_orderAt",-10]) < 2) exitWith {["orderError","Wait a moment before sending another order."] call _reply;};
 // Retain completed records for mission debrief. Never evict history.
 if (count fieldlink_tablet_orders >= 512) exitWith {["orderError","Mission order limit reached. History is retained for debrief."] call _reply;};
 _unit setVariable ["fieldlink_tablet_orderAt",serverTime];
 private _target = _targets select 1 select _index;
 _target set [1,(_target select 1) select [0,128]];
 private _recipients = _target select 2;
 fieldlink_tablet_orderId = fieldlink_tablet_orderId+1; fieldlink_tablet_orderRevision = fieldlink_tablet_orderRevision+1;
 private _id = fieldlink_tablet_orderId;
 private _states = _recipients apply {[getPlayerUID _x,(name _x) select [0,64],"New",serverTime]};
 fieldlink_tablet_orders pushBack [_id,_side,_uid,(name _unit) select [0,64],_type,+_pos,_text,serverTime,_states,_target select 1,false,fieldlink_tablet_orderRevision,_token,_routes,(_targets select 0) == "platoon",_recipients apply {getPlayerUID _x}];
 fieldlink_tablet_alertId = fieldlink_tablet_alertId+1;
 private _alert = [fieldlink_tablet_alertId,2,serverTime,name _unit,groupId group _unit,[],+_pos,"ORDER",false,[_id,_type,_target select 1]];
 {
  private _dest = str _side+":"+getPlayerUID _x;
  private _history = fieldlink_tablet_alertBoxes getOrDefault [_dest,[]]; _history pushBack (+_alert);
  if (count _history > 100) then {_history deleteAt 0;}; fieldlink_tablet_alertBoxes set [_dest,_history];
 } forEach _recipients;
 ["orderSent",[_token,_id]] call _reply;
};
private _id = _payload param [0,-1,[0]];
private _index = fieldlink_tablet_orders findIf {(_x select 0) == _id && {[_x,_uid,_side] call FIELDLINK_FUNC(tablet,orderVisible)}};
if (_index < 0) exitWith {["orderError","Order unavailable."] call _reply;};
private _order = fieldlink_tablet_orders select _index;
private _changed = false;
if (_action == "orderShare") then {
 private _allowed = [_order,_uid,_session select 2,_side] call FIELDLINK_FUNC(tablet,orderCanShare);
 if (_allowed) then {
  private _states = _order select 8;
  private _new = (units group _unit) select {isPlayer _x && {side group _x == _side} && {private _id = getPlayerUID _x; _id != "" && {(_states findIf {(_x select 0) == _id}) < 0}}};
  if (count _states+count _new > 128) exitWith {["orderError","Order recipient limit reached."] call _reply;};
  {
   _states pushBack [getPlayerUID _x,(name _x) select [0,64],"New",serverTime];
   fieldlink_tablet_alertId = fieldlink_tablet_alertId+1;
   private _alert = [fieldlink_tablet_alertId,2,serverTime,_order select 3,groupId group _unit,[],_order select 5,"ORDER",false,[_id,_order select 4,_order select 9]];
   private _dest = str _side+":"+getPlayerUID _x;
   private _box = fieldlink_tablet_alertBoxes getOrDefault [_dest,[]]; _box pushBack _alert;
   if (count _box > 100) then {_box deleteAt 0;}; fieldlink_tablet_alertBoxes set [_dest,_box];
  } forEach _new;
  _changed = _new isNotEqualTo [];
 };
};
if (_action == "orderCancel" && {(_order select 2) == _uid} && {!(_order select 10)}) then {_order set [10,true]; _changed = true;};
if (_action == "orderRespond") then {
 private _response = _payload param [1,"",[""]];
 private _recipient = (_order select 8) findIf {(_x select 0) == _uid};
 if (_recipient >= 0) then {
  private _state = _order select 8 select _recipient;
  if ([_state select 2,_response,_order select 10] call FIELDLINK_FUNC(tablet,orderTransition)) then {_state set [2,_response]; _state set [3,serverTime]; _changed = true;};
 };
};
if (_changed) then {fieldlink_tablet_orderRevision = fieldlink_tablet_orderRevision+1; _order set [11,fieldlink_tablet_orderRevision];};
["orderResult",[_id,_changed]] call _reply;
