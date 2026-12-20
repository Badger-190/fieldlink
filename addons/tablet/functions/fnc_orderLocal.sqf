#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_value",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {!("orders" in (fieldlink_tablet_access select 3))}) exitWith {};
if (_mode == "open") exitWith {
 if (!(_value isEqualType 0)) exitWith {};
 _d setVariable ["orderOpen",_value]; ["page","orders"] call FIELDLINK_FUNC(tablet,ui);
 ["orders"] call FIELDLINK_FUNC(tablet,web); ["orderSync",[fieldlink_tablet_orderCursor,true]] call FIELDLINK_FUNC(tablet,request);
};
if (_mode == "debrief") exitWith {
 fieldlink_tablet_debrief = true; fieldlink_tablet_replay = [];
 ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},true]] call FIELDLINK_FUNC(tablet,request);
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui); ["drawingState"] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "live") exitWith {
 fieldlink_tablet_debrief = false; fieldlink_tablet_replay = [];
 ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},false]] call FIELDLINK_FUNC(tablet,request);
 ["drawingState"] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "pickCancel") exitWith {_d setVariable ["orderPicking",false]; ["page","orders"] call FIELDLINK_FUNC(tablet,ui);};
if (_mode == "picked") exitWith {
 if (!(_d getVariable ["orderPicking",false])) exitWith {};
 private _draft = _d getVariable ["orderDraft",["Move","",[],[]]]; _draft set [3,_value]; _d setVariable ["orderDraft",_draft];
 _d setVariable ["orderPicking",false]; ["page","orders"] call FIELDLINK_FUNC(tablet,ui);
};
if (_mode == "draft" || {_mode == "pick"} || {_mode == "send"} || {_mode == "route"}) exitWith {
 if (!(_value isEqualType []) || {count _value != 4}) exitWith {};
 _value params ["_type","_target","_chars","_pos"];
 if (!(_chars isEqualType []) || {count _chars > 500} || {(_chars findIf {!(_x isEqualType 0) || {_x < 0} || {_x > 1114111} || {_x != floor _x}}) >= 0}) exitWith {};
 _d setVariable ["orderDraft",_value];
 if (_mode == "route") exitWith {_d setVariable ["drawOrder",true]; _d setVariable ["drawTool","free"]; ["page","bft"] call FIELDLINK_FUNC(tablet,ui);};
 if (_mode == "pick") exitWith {_d setVariable ["orderPicking",true]; ["page","bft"] call FIELDLINK_FUNC(tablet,ui);};
 if (_mode == "send") then {
  if ((_d getVariable ["orderPending",""]) != "") exitWith {};
  private _token = format ["%1:%2:%3",clientOwner,diag_tickTime,random 1e6];
  _d setVariable ["orderPending",_token];
  ["orderSend",[_type,_target,toString _chars,_pos,_token,_d getVariable ["orderDrawings",[]]]] call FIELDLINK_FUNC(tablet,request);
  [_d,_token] spawn {disableSerialization; params ["_d","_token"]; uiSleep 8;
   if (!isNull _d && {(_d getVariable ["orderPending",""]) == _token}) then {_d setVariable ["orderPending",""]; ["orders"] call FIELDLINK_FUNC(tablet,web); ["status","No order confirmation. Check Sent orders before trying again."] call FIELDLINK_FUNC(tablet,web);};
  };
 };
};
if (_mode in ["respond","cancel","locate","replay","share"]) then {
 if (!(_value isEqualType []) || {count _value < 1}) exitWith {};
 private _id = _value select 0;
 private _i = fieldlink_tablet_ordersClient findIf {(_x select 0) == _id}; if (_i < 0) exitWith {};
 if (_mode == "share") then {["orderShare",[_id]] call FIELDLINK_FUNC(tablet,request);};
 if (_mode == "replay") then {fieldlink_tablet_replay = [_id]; fieldlink_tablet_debrief = false;};
 if (_mode == "respond") then {if ((_value param [1,""]) == "Complete") then {fieldlink_tablet_replay = fieldlink_tablet_replay-[_id]; fieldlink_tablet_debrief = false;}; ["orderRespond",_value] call FIELDLINK_FUNC(tablet,request);};
 if (_mode == "cancel") then {["orderCancel",[_id]] call FIELDLINK_FUNC(tablet,request);};
 if (_mode in ["locate","replay"]) then {
  private _pos = fieldlink_tablet_ordersClient select _i select 4;
  ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
  uiNamespace setVariable ["fieldlink_tablet_view",[worldName,0.05,_pos]]; ["restore",_d] call FIELDLINK_FUNC(tablet,view);
 };
};
