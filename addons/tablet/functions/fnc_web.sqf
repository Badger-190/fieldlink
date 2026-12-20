#include "\z\fieldlink\addons\main\script_function.hpp"
// Valid CT_WEBBROWSER events (Bohemia CT_WEBBROWSER documentation).
// HEMTT 1.24 lacks these events and its ignore list compares command names.
// Named event values avoid only these false positives, preserving other event checks.
private _browserPageEvent = "PageLoaded";
private _browserDialogEvent = "JSDialog";
disableSerialization;
params ["_mode",["_arg",[]],["_extra",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d) exitWith {};
if (_d getVariable ["planner",false]) exitWith {if (_mode == "status") then {["status",_arg] call FIELDLINK_FUNC(tablet,planner);} else {["state"] call FIELDLINK_FUNC(tablet,planner);};};
if (_mode == "saveProfiles") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {[_c,"Tablet","saveProfiles",[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "orbat") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) == "orbat"}) then {[_c,"Tablet","orbat",[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "uav") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) == "uav"}) then {[_c,"Tablet","uav",[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "ops") exitWith {
 {private _c = _x; if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) in ["opboard","command","bft"]}) then {
  private _code = str _arg;
  if ((_c getVariable ["opsSignature",""]) != _code) then {_c setVariable ["opsSignature",_code]; [_c,"Tablet","ops",[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
 };} forEach [_d displayCtrl 17850];
};
if (_mode == "create") exitWith {
 _arg params ["_id","_rect","_view"];
 private _native = ["create",_d,["Tablet",_id,_rect,_view]] call FIELDLINK_FUNC(main,uiSurface);
 if (!isNull _native) exitWith {_native;};
 private _c = _d ctrlCreate ["fieldlink_tablet_browser",_id];
 _c ctrlSetPosition _rect; _c ctrlCommit 0;
 _c setVariable ["view",_view];
 _c ctrlAddEventHandler ["MouseZChanged",{
  params ["_c","_delta"];
  if ((_c getVariable ["view",""]) in ["support","jtac","fo"]) then {[_c,"Tablet","supportWheel",[-80*_delta]] call FIELDLINK_FUNC(main,uiMessage);};
 }];
 // PageLoaded is the engine-defined safe point for ExecJS. Also request the
 // handshake here in case the native API was not ready during inline script.
 _c ctrlAddEventHandler [_browserPageEvent,{
  private _c = _this select 0;
  [_c,["ExecJS","if(window.Fieldlink){window.Fieldlink.boot();}"]] call fieldlink_tablet_browserAction;
 }];
 _c ctrlAddEventHandler [_browserDialogEvent,{
  params ["_c","_confirm","_message"];
  if (count _message < 32768) then {
   private _data = parseSimpleArray _message;
   // Defer mutations until after Chromium receives its dialog response.
   [_c,_data] spawn {disableSerialization; params ["_c","_data"]; uiSleep .001;
    if (!isNull _c) then {["event",_c,_data] call fieldlink_fnc_tablet_web;};
   };
  };
  true
 }];
 [_c,["OpenDataAsURL",(["document","Tablet","\z\fieldlink\addons\tablet\ui\tablet.html"] call FIELDLINK_FUNC(main,uiProvider))]] call fieldlink_tablet_browserAction;
 [_c,"\z\fieldlink\addons\tablet\ui\tablet.html","fieldlink_tablet_browserAction","Tablet"] call FIELDLINK_FUNC(main,uiDocumentWatch);
 _c
};
if (_mode in ["support","supportReset"]) exitWith {
 private _selected = _d getVariable ["supportOpen",-1];
 private _rows = fieldlink_tablet_supportClient apply {private _row = +_x; if ((_row select 0) != _selected) then {_row set [8,[]]; _row set [13,[]];}; _row};
 private _state = [_rows,fieldlink_tablet_supportState,getPlayerUID player,_d getVariable ["supportDraft",[]],_selected,fieldlink_tablet_supportMarkers,_d getVariable ["supportAuto",[]],fieldlink_tablet_supportPinned,fieldlink_tablet_supportComputer,fieldlink_tablet_supportClient select {[_x,getPlayerUID player,str side group player,fieldlink_tablet_branch,fieldlink_tablet_role,fieldlink_tablet_access select 3] call FIELDLINK_FUNC(tablet,supportPinAllowed)} apply {_x select 0}];
 private _code = str [_state,_mode == "supportReset"];
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["supportSignature",""]) != _code}) then {_c setVariable ["supportSignature",_code]; [_c,"Tablet","support",[_state,_mode == "supportReset"]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode in ["armor","armorLoad","armorApplied"]) exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) in ["crew","platoon","mycrew"]}) then {
  [_c,"Tablet",_mode,[_arg]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode in ["organization","orgApplied","airLoad"]) exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) in ["flight","squadron","myflight","engineer","teamservices"]}) then {[_c,"Tablet",_mode,[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "allUnits") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false] && {(_c getVariable ["view",""]) == "bft"}) then {[_c,"Tablet","allUnits",[fieldlink_tablet_allUnitsState]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "prefs") exitWith {
 {
  private _slot = _x getVariable ["keySlot",-1];
  if (_slot >= 0) then {
   private _app = (fieldlink_tablet_prefs select 0) select _slot;
   _x setVariable ["app",_app]; _x ctrlSetTooltip format ["F%1: %2",_slot+1,toUpper _app];
  };
 } forEach allControls _d;
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {[_c,"Tablet","prefs",[fieldlink_tablet_prefs]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode == "status") exitWith {
 _d setVariable ["webStatus",_arg];
 {if (_x getVariable ["ready",false]) then {[_x,"Tablet","status",[_arg,_d getVariable ["busy",false]]] call FIELDLINK_FUNC(main,uiMessage);};} forEach [_d displayCtrl 17850,_d displayCtrl 17851];
};
if (_mode == "mail") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {
  private _rows = fieldlink_tablet_mail apply {private _row = +_x; _row pushBack (if (count (_row select 8) == 3) then {[(_row select 8)] call fieldlink_fnc_tablet_grid} else {""}); _row};
  private _state = [_rows,fieldlink_tablet_directory,getPlayerUID player,fieldlink_tablet_mailRead,(_d getVariable ["mailPending",""]) != "",_d getVariable ["mailRecipient",""]];
  [_c,"Tablet","mail",[_state]] call FIELDLINK_FUNC(main,uiMessage);
  _d setVariable ["mailRecipient",""];
 };
};
if (_mode == "mailResult") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {[_c,"Tablet","mailResult",[_arg]] call FIELDLINK_FUNC(main,uiMessage);};
};
if (_mode in ["squad","squadDirectory"]) exitWith {
 if (_mode == "squadDirectory" && {_d getVariable ["busy",false]}) exitWith {};
 private _c = _d displayCtrl 17850;
 if ((_c getVariable ["view",""]) != "squad" || {!(_c getVariable ["ready",false])}) exitWith {};
 private _state = [fieldlink_tablet_squadDraft,fieldlink_tablet_squadDirectory,getPlayerUID player,name player];
 private _method = ["squadDirectory","squad"] select (_mode == "squad");
 [_c,"Tablet",_method,[_state]] call FIELDLINK_FUNC(main,uiMessage);
};
if (_mode == "drawingState") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {
  private _s = [_d getVariable ["drawTool","pan"],_d getVariable ["drawScope","squad"],_d getVariable ["drawOrder",false],fieldlink_tablet_debrief,count fieldlink_tablet_replay > 0,uiNamespace getVariable ["fieldlink_tablet_drawColor",0]];
  [_c,"Tablet","drawingState",[_s]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode in ["orders","orderReset"]) exitWith {
 private _rows = fieldlink_tablet_ordersClient apply {private _row = +_x; _row set [11,count (_row param [11,[]])]; _row insert [11,[([_row select 4] call FIELDLINK_FUNC(tablet,grid))]]; _row};
 private _state = [_rows,fieldlink_tablet_orderTargets,getPlayerUID player,fieldlink_tablet_orderMode,_d getVariable ["orderDraft",["Move","",[],[]]],_d getVariable ["orderOpen",-1],(_d getVariable ["orderPending",""]) != "",_mode == "orderReset",count (_d getVariable ["orderDrawings",[]])];
 private _encoded = str _state;
 {if (_x getVariable ["ready",false] && {(_x getVariable ["ordersSignature",""]) != _encoded}) then {_x setVariable ["ordersSignature",_encoded]; [_x,"Tablet","orders",[_state]] call FIELDLINK_FUNC(main,uiMessage);};} forEach [_d displayCtrl 17850,_d displayCtrl 17851];
};
if (_mode == "medical") exitWith {
 private _c = _d displayCtrl 17850;
 if ((_c getVariable ["view",""]) == "medic" && {_c getVariable ["ready",false]}) then {
  private _state = [_d getVariable ["medicalGroup","Squad"],_d getVariable ["medicalRows",[]],serverTime];
  [_c,"Tablet","medical",[_state]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode == "alerts") exitWith {
 private _c = _d displayCtrl 17850;
 if (_c getVariable ["ready",false]) then {
  private _rows = fieldlink_tablet_alerts apply {private _row = +_x; _row pushBack (if (count (_row select 6) == 3) then {[_row select 6,10] call FIELDLINK_FUNC(tablet,grid)} else {""}); _row};
  [_c,"Tablet","alerts",[_rows]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode == "mySquad") exitWith {
 private _c = _d displayCtrl 17850;
 if ((_c getVariable ["view",""]) == "mysquad" && {_c getVariable ["ready",false]}) then {
  [_c,"Tablet","mySquad",[_arg]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode == "intel") exitWith {
 private _c = _d displayCtrl 17850;
 if ((_c getVariable ["view",""]) == "intel" && {_c getVariable ["ready",false]}) then {
  [_c,"Tablet","intel",[_arg]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode == "cameraState") exitWith {
 private _state = _d displayCtrl 17862;
 _state ctrlSetText _arg;
 _state ctrlShow ((_arg find "LIVE:") != 0);
};
if (_mode == "cameras") exitWith {
 private _c = _d displayCtrl 17850;
 if ((_c getVariable ["view",""]) == "cameras" && {_c getVariable ["ready",false]}) then {
  [_c,"Tablet",_mode,[_arg]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode == "ready") exitWith {
 private _c = _arg;
 _c setVariable ["ready",true];
 private _state = [_c getVariable ["view","login"],fieldlink_tablet_role,fieldlink_tablet_roles,fieldlink_tablet_prefs,_d getVariable ["markerPayload",[]],(call fieldlink_fnc_tablet_catalog) apply {_x select 0},_d getVariable ["markerGrid",""],fieldlink_tablet_branch,fieldlink_tablet_access select 3,_d getVariable ["missingPermissions",[]],fieldlink_tablet_access select 2,getPlayerUID player == FIELDLINK_PHONE_RESERVED_UID,(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_useDefaultTheme",false],_d getVariable ["opsEdit",false],["data"] call FIELDLINK_FUNC(main,theme),["list"] call FIELDLINK_FUNC(main,theme),["selected"] call FIELDLINK_FUNC(main,uiProvider),["list"] call FIELDLINK_FUNC(main,uiProvider)];
 [_c,"Tablet","render",[_state]] call FIELDLINK_FUNC(main,uiMessage);
 ["status",_d getVariable ["webStatus",""]] call fieldlink_fnc_tablet_web;
 ["mail"] call fieldlink_fnc_tablet_web;
 ["alerts"] call FIELDLINK_FUNC(tablet,web);
 ["orders"] call FIELDLINK_FUNC(tablet,web);
 if ((_c getVariable ["view",""]) in ["settings","branch"]) then {["list"] call FIELDLINK_FUNC(tablet,saves);};
 ["supportReset"] call FIELDLINK_FUNC(tablet,web);
 if ((_c getVariable ["view",""]) in ["support","jtac","fo"]) then {["supportSync",[fieldlink_tablet_supportCursor,true]] call FIELDLINK_FUNC(tablet,request);};
 if ((_c getVariable ["view",""]) == "bft" && {_d getVariable ["supportPicking",false]}) then {[_c,"Tablet","supportPicking",[]] call FIELDLINK_FUNC(main,uiMessage);};
 if ((_c getVariable ["view",""]) in ["flight","squadron","myflight","engineer","teamservices"]) then {["orgSync"] call FIELDLINK_FUNC(tablet,request);};
 ["allUnits"] call FIELDLINK_FUNC(tablet,web);
 if ((_c getVariable ["view",""]) == "orbat") then {["orbatSync",[]] call FIELDLINK_FUNC(tablet,request);};
 if ((_c getVariable ["view",""]) in ["opboard","command","bft"]) then {["commandSync",[(_c getVariable ["view",""]) == "command",true]] call FIELDLINK_FUNC(tablet,request); ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
 ["drawingState"] call FIELDLINK_FUNC(tablet,web);
 if ((_c getVariable ["view",""]) == "opboard" && {_d getVariable ["opsReturnDraft",false]}) then {_d setVariable ["opsReturnDraft",false]; [_c,"Tablet","opsDraftFocus",[]] call FIELDLINK_FUNC(main,uiMessage);};
 if ((_c getVariable ["view",""]) == "orders") then {["orderSync",[fieldlink_tablet_orderCursor,true]] call FIELDLINK_FUNC(tablet,request);};
 if ((_c getVariable ["view",""]) == "bft" && {_d getVariable ["orderPicking",false]}) then {[_c,"Tablet","orderPicking",[]] call FIELDLINK_FUNC(main,uiMessage);};
 if ((_c getVariable ["view",""]) == "medic") then { _d setVariable ["medicalRows",[]]; _d setVariable ["medicalSelected",""]; ["medical",[""]] call FIELDLINK_FUNC(tablet,request);};
 if ((_c getVariable ["view",""]) in ["crew","platoon","mycrew"]) then {["armorSync"] call FIELDLINK_FUNC(tablet,request);};
 ["squad"] call fieldlink_fnc_tablet_web;
 if ((_c getVariable ["view",""]) == "cameras") then {["cameras",["list",""]] call fieldlink_fnc_tablet_request;};
 if ((_c getVariable ["view",""]) == "uav") then {["refresh"] call FIELDLINK_FUNC(tablet,uavLocal);};
 if ((_c getVariable ["view",""]) == "intel") then {["request",["list",0]] call fieldlink_fnc_tablet_intelLocal;};
 if ((_c getVariable ["view",""]) == "mysquad") then {["mySquad"] call fieldlink_fnc_tablet_request;};
};
if (_mode != "event") exitWith {};
if (!(_extra isEqualType []) || {count _extra != 2}) exitWith {};
_extra params ["_op","_v"];
if (!(_op isEqualType 0)) exitWith {};
// The document announces readiness only after its functions are defined.
if (_op == -1) exitWith {if (!(_arg getVariable ["ready",false])) then {["ready",_arg] call fieldlink_fnc_tablet_web;};};
if (_d getVariable ["busy",false]) exitWith {};
private _view = _arg getVariable ["view",""];
// Save the six visible choices in the same event as the save request. This
// avoids relying on earlier deferred Chromium change events having completed.
private _saveKeys = {
 params ["_keys"];
 private _prefs = +fieldlink_tablet_prefs; _prefs set [0,_keys];
 private _profile = [[2,fieldlink_tablet_role,_prefs,fieldlink_tablet_access select 1,fieldlink_tablet_access select 3]] call FIELDLINK_FUNC(tablet,profile);
 if (_profile isEqualTo []) exitWith {false};
 fieldlink_tablet_prefs = _profile select 2;
 ["prefs"] call FIELDLINK_FUNC(tablet,web);
 true
};
switch (_op) do {
 case 47: {if (_view == "settings" && {_v isEqualType ""} && {["select",_v] call FIELDLINK_FUNC(main,uiProvider)}) then {["refresh","settings"] call FIELDLINK_FUNC(tablet,ui);};};
 case 46: {if (_view == "settings" && {_v isEqualType ""} && {["select",_v] call FIELDLINK_FUNC(main,theme)}) then {["refresh","settings"] call FIELDLINK_FUNC(tablet,ui);};};
 case 45: {if (_view == "opboard" && {fieldlink_tablet_role == "Battlefield Commander"}) then {private _ids = [];{_ids pushBack format ["%1:%2",diag_tickTime,_forEachIndex];} forEach (fieldlink_tablet_opsDraft select 3);[[1,worldName,parseSimpleArray str fieldlink_tablet_opsDraft,_ids]] call FIELDLINK_FUNC(tablet,plannerOpen);};};
 case 44: {if (_view in ["settings","branch"] && {_v isEqualType []} && {count _v in [2,3]} && {(_v select 0) in ["list","load","save"]} && {(_v select 0) != "save" || {_view == "settings"}}) then {private _name = _v select 1; if (_name isEqualType [] && {count _name <= 48} && {_name isEqualTypeAll 0} && {(_name findIf {_x < 32 || {_x > 126}}) < 0}) then {if ((_v select 0) == "save" && {count _v == 3} && {!([_v select 2] call _saveKeys)}) exitWith {["status","Invalid function-key choices. Settings were not saved."] call FIELDLINK_FUNC(tablet,web);};[_v select 0,toString _name] call FIELDLINK_FUNC(tablet,saves);};};};
 case 43: {if (_view == "orbat" && {_v isEqualType []}) then {["orbatUpdate",_v] call FIELDLINK_FUNC(tablet,request);};};
 case 42: {if (_view == "footer" && {_v isEqualType true}) then {_arg ctrlShow _v;};};
 case 41: {if (fieldlink_tablet_role != "" && {!(_view in ["login","branch","restore","footer"])}) then {["back"] call FIELDLINK_FUNC(tablet,action);};};
 case 40: {if (_view == "settings" && {_v isEqualType true} && {getPlayerUID player == FIELDLINK_PHONE_RESERVED_UID}) then {(call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_useDefaultTheme",_v];call FIELDLINK_FUNC(main,storageFlush);["ready",_arg] call FIELDLINK_FUNC(tablet,web);};};
 case 39: {if (_view == "uav" && {_v isEqualType []} && {count _v == 2} && {_v isEqualTypeAll ""}) then {_v call FIELDLINK_FUNC(tablet,uavLocal);};};
 case 38: {if (_v isEqualType [] && {count _v == 2}) then {
   private _decode = {params ["_v"]; if (!(_v isEqualType [])) exitWith {_v};
    if (count _v == 2 && {(_v select 0) isEqualTo "$text"} && {(_v select 1) isEqualType []}) exitWith {private _chars = _v select 1; if (count _chars > 3000 || {(_chars findIf {!(_x isEqualType 0) || {_x < 0} || {_x > 1114111}}) >= 0}) exitWith {""}; toString _chars};
    _v apply {[_x] call _decode}
   };
   [_v select 0,[_v select 1] call _decode] call FIELDLINK_FUNC(tablet,opsLocal);
  };};
 case 37: {
  if (!(_view in ["flight","squadron","myflight","engineer","teamservices"]) || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_op","_value"];
  if (_op in ["airSave","airLoad"] && {_view in ["flight","squadron"]}) exitWith {
   private _key = "fieldlink_tablet_airProfile_"+_view;
   if (_op == "airLoad") then {private _saved = [(call FIELDLINK_FUNC(main,storageNamespace)) getVariable [_key,[]]] call FIELDLINK_FUNC(tablet,airValidate); if (_saved isEqualTo []) then {["status","No saved template."] call FIELDLINK_FUNC(tablet,web);} else {["airLoad",_saved] call FIELDLINK_FUNC(tablet,web);};} else {private _t = [_value] call FIELDLINK_FUNC(tablet,airValidate); if (_t isNotEqualTo []) then {(call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_t]; if !(call FIELDLINK_FUNC(main,storageFlush)) exitWith {["status","Save failed. Existing file preserved."] call FIELDLINK_FUNC(tablet,web);}; ["status","Template saved. Apply separately to assign members."] call FIELDLINK_FUNC(tablet,web);};};
  };
  if (_op == "airApply") then {
   private _signature = str _value; private _pending = _d getVariable ["airSubmission",["",""]];
   if ((_pending select 0) != _signature) then {_pending = [_signature,format ["%1:%2:%3",getPlayerUID player,diag_tickTime,random 1e6]]; _d setVariable ["airSubmission",_pending];};
   _v = [_op,[_value,_pending select 1]];
  };
  ["orgUpdate",_v] call FIELDLINK_FUNC(tablet,request);
 };

 case 36: {if (_view == "bft" && {fieldlink_tablet_allUnitsState select 0}) then {["allUnits",[!(fieldlink_tablet_allUnitsState select 1)]] call FIELDLINK_FUNC(tablet,request);};};
 case 35: {
  if (!(_view in ["crew","platoon"]) || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_action","_value"];
  private _key = "fieldlink_tablet_armorProfile_"+_view;
  if (_action == "load") exitWith {private _saved = [(call FIELDLINK_FUNC(main,storageNamespace)) getVariable [_key,[]],([24,32] select (_view == "platoon"))] call FIELDLINK_FUNC(tablet,armorValidate); if (_saved isEqualTo []) then {["status","No saved template."] call FIELDLINK_FUNC(tablet,web);} else {["armorLoad",_saved] call FIELDLINK_FUNC(tablet,web);};};
  if (_action == "type" && {_view == "crew"} && {_value in ["Tank","Artillery","Mechanized"]}) exitWith {["armorType",[_value]] call FIELDLINK_FUNC(tablet,request);};
  private _t = [_value,([24,32] select (_view == "platoon"))] call FIELDLINK_FUNC(tablet,armorValidate);
  if (_t isEqualTo []) exitWith {};
  if (_action == "save") then {(call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_t]; if !(call FIELDLINK_FUNC(main,storageFlush)) exitWith {["status","Save failed. Existing file preserved."] call FIELDLINK_FUNC(tablet,web);}; ["status","Template saved. Apply assignments separately."] call FIELDLINK_FUNC(tablet,web);};
  if (_action == "apply") then {["armorApply",[_t,format ["%1:%2",getPlayerUID player,diag_tickTime]]] call FIELDLINK_FUNC(tablet,request);};
 };
 case 34: {if (_view in ["support","jtac","fo","bft","alerts","home"] && {_v isEqualType []} && {count _v == 2}) then {_v call FIELDLINK_FUNC(tablet,supportLocal);};};
 case 31: {
  if (!(_v isEqualType []) || {count _v != 2}) exitWith {};
  _v params ["_mode","_value"];
  if ((_view == "orders" && {_mode in ["draft","pick","send","respond","cancel","locate","open","route","share","replay","debrief"]}) || {_view == "footer" && {_mode == "open"}} || {_view == "bft" && {_mode in ["pickCancel","live","debrief"]}}) then {[_mode,_value] call FIELDLINK_FUNC(tablet,orderLocal);};
 };
 case 33: {
  if (_view != "bft" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_mode","_value"];
  if (_mode in ["tool","scope","undo","finish","color"]) then {[_mode,_value] call FIELDLINK_FUNC(tablet,drawingLocal);};
 };
 case 32: {
  if (_view != "settings" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_mode","_value"];
  if (count fieldlink_tablet_prefs < 11) then {fieldlink_tablet_prefs set [10,[1,5]];};
  if (_mode == "tone" && {_value in [0,1,2,3,4,5,6,7,8,9]}) then {(fieldlink_tablet_prefs select 10) set [0,_value];};
  if (_mode == "volume" && {_value in [0,1,2,3,4,5]}) then {(fieldlink_tablet_prefs select 10) set [1,_value]; ["stopPreview"] call FIELDLINK_FUNC(tablet,notification);};
  if (_mode == "preview") then {["commandPreview"] call FIELDLINK_FUNC(tablet,notification);};
 };

 case 28: {
  if (_view != "medic" || {!("medic" in (fieldlink_tablet_access select 3))} || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_id"];
  if (_kind == "mascal") exitWith {["mascal"] call FIELDLINK_FUNC(tablet,request);};
  if (_kind == "select" && {_id isEqualType ""}) exitWith {
   _d setVariable ["medicalSelected",_id]; ["medical",[_id]] call FIELDLINK_FUNC(tablet,request);
  };
  private _i = (_d getVariable ["medicalRows",[]]) findIf {(_x select 0) == _id};
  if (_kind == "locate" && {_i >= 0}) then {
   private _row = (_d getVariable "medicalRows") select _i;
   private _pos = _row select 2;
   ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
   _d setVariable ["medicalPosition",[_pos,"PATIENT: "+(_row select 1)]];
   uiNamespace setVariable ["fieldlink_tablet_view",[worldName,0.05,_pos]];
   ["restore",_d] call FIELDLINK_FUNC(tablet,view);
  };
 };
 case 29: {
  if (_view != "alerts" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_id"];
  private _i = fieldlink_tablet_alerts findIf {(_x select 0) == _id}; if (_i < 0) exitWith {};
  private _row = fieldlink_tablet_alerts select _i;
  if (_kind == "order" && {(_row select 7) == "ORDER"}) exitWith {["open",_row select 9 select 0] call FIELDLINK_FUNC(tablet,orderLocal);};
  if (_kind == "read") then {_row set [8,true]; ["alertRead",[_id]] call FIELDLINK_FUNC(tablet,request); ["alerts"] call FIELDLINK_FUNC(tablet,web);};
  if (_kind == "locate") then {
   private _pos = _row select 6;
   ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
   _d setVariable ["medicalPosition",[_pos,if ((_row select 7) == "ORDER") then {"ORDER: "+(_row select 9 select 1)} else {"MASCAL: "+(_row select 4)}]];
   uiNamespace setVariable ["fieldlink_tablet_view",[worldName,0.05,_pos]];
   ["restore",_d] call FIELDLINK_FUNC(tablet,view);
  };
 };
 case 30: {
  if (_view != "settings" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_value"];
  if (count fieldlink_tablet_prefs < 10) then {fieldlink_tablet_prefs set [9,[0,5]];};
  if (_kind == "tone" && {_value in [0,1,2,3,4,5,6,7,8,9]}) then {(fieldlink_tablet_prefs select 9) set [0,_value];};
  if (_kind == "volume" && {_value in [0,1,2,3,4,5]}) then {(fieldlink_tablet_prefs select 9) set [1,_value]; ["stopPreview"] call FIELDLINK_FUNC(tablet,notification);};
  if (_kind == "preview") then {["mascalPreview"] call FIELDLINK_FUNC(tablet,notification);};
 };

 case 25: {if (_view in ["branch","settings"] && {_v in ["Infantry","Armor","Air"]}) then {["branch",_v] call fieldlink_fnc_tablet_action;};};
 case 26: {if (_view in ["login","settings","restore"]) then {_d setVariable ["restore",false]; ["page","branch"] call fieldlink_fnc_tablet_ui;};};
 case 27: {if (_view == "restore") then {["restoreContinue"] call fieldlink_fnc_tablet_action;};};
 case 24: {
  if (_view != "settings" || {!(_v isEqualType [])} || {count _v != 3}) exitWith {};
  _v params ["_mode","_slot","_choice"];
  if (_mode == "volume") exitWith {
   if (_slot in [0,1] && {_choice in [0,1,2,3,4,5]}) then {(fieldlink_tablet_prefs select 8) set [_slot,_choice]; ["stopPreview"] call fieldlink_fnc_tablet_notification;};
  };
  if (!(_slot in [0,1]) || {!(_choice in ([[0,1,2,3],[0,1,2,3,4,5,6,7,8,9]] select _slot))}) exitWith {};
  if (_mode == "set") then {(fieldlink_tablet_prefs select 7) set [_slot,_choice];};
  if (_mode == "preview") then {["preview",_slot,_choice] call fieldlink_fnc_tablet_notification;};
 };
 case 23: {
  if (_view != "cameras" || {!(_v isEqualType "")} || {count _v > 100}) exitWith {};
  ["stop"] call fieldlink_fnc_tablet_camera;
  _d setVariable ["cameraRequested",_v];
  if (_v == "") then {["cameraState","Select a squad camera"] call fieldlink_fnc_tablet_web;} else {
   ["cameraState","Connecting..."] call fieldlink_fnc_tablet_web;
   ["cameras",["watch",_v]] call fieldlink_fnc_tablet_request;
  };
 };

 case 22: {
  if (_view != "intel" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_value"];
  if (_kind in ["list","read","diary"]) exitWith {["request",[_kind,_value]] call fieldlink_fnc_tablet_intelLocal;};
  if (_kind == "stop") exitWith {["stop"] call fieldlink_fnc_jamming_intelAudio;};
  if (_kind == "play" && {_value isEqualType ""} && {count _value <= 100}) then {["play",_value] call fieldlink_fnc_jamming_intelAudio;};
 };

 case 21: {
  if (_view != "mysquad" || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_uid"];
  if (!(_uid isEqualType "") || {_uid == ""} || {!(_kind in ["message","locate"])}) exitWith {};
  private _i = (units group player) findIf {getPlayerUID _x == _uid};
  if (_i < 0) exitWith {["status","This person is no longer in your squad."] call fieldlink_fnc_tablet_web;};
  private _member = (units group player) select _i;
  if (!alive _member) exitWith {["status","This person is unavailable."] call fieldlink_fnc_tablet_web;};
  if (_kind == "message") then {
   _d setVariable ["mailRecipient",_uid];
   ["page","messages"] call fieldlink_fnc_tablet_ui;
   ["mailSync",[fieldlink_tablet_mailCursor,true]] call fieldlink_fnc_tablet_request;
  } else {
   private _pos = getPosATL _member;
   ["page","bft"] call fieldlink_fnc_tablet_ui;
   uiNamespace setVariable ["fieldlink_tablet_view",[worldName,0.05,_pos]];
   ["restore",_d] call fieldlink_fnc_tablet_view;
  };
 };

 case 20: {
  if (_view != "squad" || {!("squad" in (fieldlink_tablet_access select 3))} || {!(_v isEqualType [])} || {count _v != 2}) exitWith {};
  _v params ["_kind","_encoded"];
  if (!(_kind in ["draft","save","apply"]) || {!(_encoded isEqualType [])} || {count _encoded != 3}) exitWith {};
  private _decode = {params ["_chars","_limit"]; if (!(_chars isEqualType []) || {count _chars > _limit} || {(_chars findIf {!(_x isEqualType 0) || {_x < 32} || {_x > 1114111} || {_x != floor _x}}) >= 0}) exitWith {""}; toString _chars};
  _encoded params ["_name","_colors","_teams"];
  if (!(_teams isEqualType []) || {count _teams != 2} || {(_teams findIf {!(_x isEqualType []) || {count _x > 12}}) >= 0}) exitWith {};
  private _decodedTeams = _teams apply {_x apply {if (_x isEqualType [] && {count _x in [4,5]}) then {[_x select 0,[_x select 1,64] call _decode,_x select 2,_x select 3,_x param [4,""]]} else {[]}}};
  private _roster = [[[_name,32] call _decode,_colors,_decodedTeams]] call fieldlink_fnc_tablet_squadValidate;
  if (_roster isEqualTo []) exitWith {};
  fieldlink_tablet_squadDraft = _roster;
  if (_kind == "save") then {["save"] call fieldlink_fnc_tablet_action; ["status","Squad roster, role and settings saved."] call fieldlink_fnc_tablet_web;};
  if (_kind == "apply") then {
   _d setVariable ["busy",true]; ["status","Applying squad..."] call fieldlink_fnc_tablet_web;
   private _token = format ["%1:%2",clientOwner,diag_tickTime];
   ["squadApply",[_roster,_token]] call fieldlink_fnc_tablet_request;
   [_d] spawn {disableSerialization; params ["_d"]; uiSleep 8; if (!isNull _d && {_d getVariable ["busy",false]}) then {_d setVariable ["busy",false]; ["status","No squad confirmation. Check your group before applying again."] call fieldlink_fnc_tablet_web;};};
  };
 };

 case 10: {
  if (_view != "messages" || {!(_v isEqualType [])} || {count _v != 4} || {(_d getVariable ["mailPending",""]) != ""}) exitWith {};
  _v params ["_type","_target","_chars","_attach"];
  if (!(_chars isEqualType []) || {count _chars > 500} || {(_chars findIf {!(_x isEqualType 0) || {_x < 0} || {_x > 1114111} || {_x != floor _x}}) >= 0}) exitWith {};
  private _token = format ["%1:%2:%3",clientOwner,diag_tickTime,random 1000000];
  _d setVariable ["mailPending",_token];
  ["mailSend",[_type,_target,toString _chars,_attach,_token]] call fieldlink_fnc_tablet_request;
  [_d,_token] spawn {disableSerialization; params ["_d","_token"]; uiSleep 6;
   if (!isNull _d && {(_d getVariable ["mailPending",""]) == _token}) then {
    _d setVariable ["mailPending",""]; ["mailResult",false] call fieldlink_fnc_tablet_web;
    ["status","No delivery confirmation. Check history before sending again."] call fieldlink_fnc_tablet_web;
   };
  };
 };
 case 11: {
  if (_view != "messages" || {!(_v isEqualType 0)}) exitWith {};
  private _i = fieldlink_tablet_mail findIf {(_x select 0) == _v};
  if (_i < 0) exitWith {};
  private _pos = (fieldlink_tablet_mail select _i) select 8;
  if (count _pos != 3) exitWith {};
  ["page","bft"] call fieldlink_fnc_tablet_ui;
  _d setVariable ["mailPosition",_pos];
  uiNamespace setVariable ["fieldlink_tablet_view",[worldName,0.05,_pos]];
  ["restore",_d] call fieldlink_fnc_tablet_view;
 };
 case 12: {
  if (_view != "messages" || {!(_v isEqualType [])} || {count _v > 100}) exitWith {};
  {if (_x in _v) then {fieldlink_tablet_mailRead pushBackUnique _x;};} forEach (fieldlink_tablet_mail apply {_x select 0});
 };

 case 0: {if (_v in ["home","bft","settings","messages","orbat","opboard","command","flight","squadron","myflight","engineer","teamservices","crew","platoon","mycrew","squad","mysquad","intel","uav","cameras","medic","alerts","orders","support","jtac","fo"] && {_view != "login"} && {fieldlink_tablet_role != ""}) then {["page",_v] call fieldlink_fnc_tablet_action;};};
 case 1: {if (_view in ["login","settings"] && {_v isEqualType 0} && {_v >= 0} && {_v < count fieldlink_tablet_roles} && {_v == floor _v}) then {_d setVariable ["restore",false]; ["login",fieldlink_tablet_roles select _v] call fieldlink_fnc_tablet_action;};};
 case 2: {if (_view in ["branch","settings"]) then {["restore"] call fieldlink_fnc_tablet_action;};};
 case 3: {if (_view == "settings" && {[_v] call _saveKeys}) then {["save"] call fieldlink_fnc_tablet_action;};};
 case 4: {
  if (_view == "settings" && {_v isEqualType []} && {count _v == 2}) then {
   _v params ["_slot","_app"];
   if (_slot isEqualType 0 && {_slot in [0,1,2,3,4,5]} && {_app in ["home","bft","settings","messages","orbat","opboard","command","flight","squadron","myflight","engineer","teamservices","crew","platoon","mycrew","squad","mysquad","intel","uav","cameras","medic","alerts","orders","support","jtac","fo"]}) then {
    (fieldlink_tablet_prefs select 0) set [_slot,_app];
    ["prefs"] call fieldlink_fnc_tablet_web;
   };
  };
 };
 case 5: {if (_view in ["settings","bft"] && {_v in [1,2,3,4,5]} && {_view == "settings" || {_v == 5}}) then {["pref",_v] call fieldlink_fnc_tablet_action;};};
 case 6: {if (_view == "settings" && {_v in [6,8,10]}) then {fieldlink_tablet_prefs set [6,_v];};};
 case 7: {if (_view == "bft" && {_v == "centre"}) then {[_v] call fieldlink_fnc_tablet_action;};};

};
