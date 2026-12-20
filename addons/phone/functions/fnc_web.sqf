#include "\z\fieldlink\addons\main\script_function.hpp"
// Valid CT_WEBBROWSER events (Bohemia CT_WEBBROWSER documentation).
// HEMTT 1.24 lacks these events and its ignore list compares command names.
// Named event values avoid only these false positives, preserving other event checks.
private _browserPageEvent = "PageLoaded";
private _browserDialogEvent = "JSDialog";
disableSerialization;
params ["_mode",["_display",displayNull],["_data",[]]];
if (isNull _display) exitWith {};
if (_mode == "create") exitWith {
 private _native = ["create",_display,["Phone",FIELDLINK_PHONE_SCREEN,_data,"phone"]] call FIELDLINK_FUNC(main,uiSurface);
 if (!isNull _native) exitWith {_native;};
 private _c = _display ctrlCreate ["fieldlink_phone_browser",FIELDLINK_PHONE_SCREEN];
 _c ctrlSetPosition _data; _c ctrlCommit 0;
 _c ctrlAddEventHandler [_browserPageEvent,{[_this select 0,["ExecJS","window.Phone&&window.Phone.boot();"]] call FIELDLINK_VAR(phone,browserAction);}];
 _c ctrlAddEventHandler [_browserDialogEvent,{
  params ["_c","_confirm","_message"];
  if (count _message < 2048) then {[_c,parseSimpleArray _message] spawn {
   disableSerialization; params ["_c","_event"]; uiSleep .001;
   if (!isNull _c) then {["event",ctrlParent _c,_event] call FIELDLINK_FUNC(phone,web);};
  };}; true
 }];
 [_c,["OpenDataAsURL",(["document","Phone",FIELDLINK_QPATH(phone,ui\phone.html)] call FIELDLINK_FUNC(main,uiProvider))]] call FIELDLINK_VAR(phone,browserAction);
 [_c,FIELDLINK_QPATH(phone,ui\phone.html),"fieldlink_phone_browserAction","Phone"] call FIELDLINK_FUNC(main,uiDocumentWatch);
};
private _c = _display displayCtrl FIELDLINK_PHONE_SCREEN;
if (_mode == "state") exitWith {
 if !(_c getVariable ["ready",false]) exitWith {};
 private _signature = str _data;
 if (_signature != (_c getVariable ["state",""])) then {
  _c setVariable ["state",_signature];
  [_c,"Phone","update",[_data]] call FIELDLINK_FUNC(main,uiMessage);
 };
};
if (_mode != "event" || {!(_data isEqualType [])} || {count _data != 2}) exitWith {};
_data params ["_op","_value"];
switch (_op) do {
 case "ready": {_c setVariable ["ready",true]; _c setVariable ["state",""]; [_display] call FIELDLINK_FUNC(phone,render);};
 case "action": {if (_value in ["open","back","call","end","restart","pause","save","volUp","volDown"]) then {[_value] call FIELDLINK_FUNC(phone,action);};};
 case "select": {if (_value isEqualType 0 && {_value == floor _value} && {_value >= 0} && {_value < count FIELDLINK_VAR(phone,rows)}) then {FIELDLINK_VAR(phone,selection) = _value; ["open"] call FIELDLINK_FUNC(phone,action);};};
 case "pref": {
  if (_value isEqualType [] && {count _value == 2}) then {
   _value params ["_slot","_choice"];
   if (_slot in [0,1] && {_choice in ([ [0,1,2],[0,1]] select _slot)}) then {FIELDLINK_VAR(phone,prefs) set [_slot,_choice]; [_display] call FIELDLINK_FUNC(phone,render);};
  };
 };
 case "preview": {if (_value == "stop") exitWith {["previewStop"] call FIELDLINK_FUNC(phone,audio);}; if (_value in ["ring","vibrate"]) then {["preview",_value] call FIELDLINK_FUNC(phone,audio);};};
 case "key": {
  if (FIELDLINK_VAR(phone,page) == "snake" && {_value isEqualType []} && {count _value == 2}) then {
   {
    _x params ["_binding","_action"]; private _entry = [FIELDLINK_NAME,_binding] call CBA_fnc_getKeybind;
    if (!isNil "_entry" && {_value in (_entry select 8)}) exitWith {[_action] call FIELDLINK_FUNC(phone,action);};
   } forEach [["snakeUp","up"],["snakeDown","down"],["snakeLeft","left"],["snakeRight","right"],["snakePause","pause"]];
  };
 };
};
