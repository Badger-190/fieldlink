#include "\z\fieldlink\addons\main\script_function.hpp"
// Trusted addon functions may rearrange native controls. Network actions stay in device APIs.
disableSerialization;
params ["_mode",["_screen",""],["_arg",[]],["_context",[]]];
if (_mode == "unload") exitWith {
 {
  _x params ["_device","_fn"];
  private _code = missionNamespace getVariable [_fn,{}];
  if (_code isEqualType {}) then {try {[_arg,_device,[]] call _code;} catch {[{"Fieldlink UI provider cleanup threw an exception"}] call FIELDLINK_FUNC(main,rptLog);};};
 } forEach (_arg getVariable ["fieldlink_uiProviderCleanup",[]]);
 _arg setVariable ["fieldlink_uiProviderCleanup",[]];true
};
private _root = configFile >> "CfgFieldlinkUIProviders";
private _store = call FIELDLINK_FUNC(main,storageNamespace);
private _selected = _store getVariable ["fieldlink_uiProvider",""];
if (_mode == "list") exitWith {
 private _rows = [["","Fieldlink layouts"]];private _names = ("getNumber (_x >> 'apiVersion') == 1" configClasses _root) apply {configName _x};_names sort true;
 {_rows pushBack [_x,getText (_root >> _x >> "displayName")];} forEach _names;_rows
};
if (_mode == "select") exitWith {
 if (!(_screen isEqualType "") || {_screen != "" && {getNumber (_root >> _screen >> "apiVersion") != 1}}) exitWith {false};
 _store setVariable ["fieldlink_uiProvider",_screen];call FIELDLINK_FUNC(main,storageFlush);
 [{format ["Fieldlink UI provider selected: %1",_screen]}] call FIELDLINK_FUNC(main,rptLog);true
};
if (_mode == "selected") exitWith {["",_selected] select (_selected != "" && {getNumber (_root >> _selected >> "apiVersion") == 1})};
private _item = "";
if (_screen in ["SR","LR","Programmer"]) then {_item = missionNamespace getVariable ["fieldlink_radios_selected",""];};
if (_screen in ["Phone","Tablet","SignalTool","Programmer"]) then {
 private _held = [player,_screen,missionNamespace getVariable ["fieldlink_uiItem"+_screen,""]] call FIELDLINK_FUNC(main,deviceItem);
 if (_held != "" && {_screen != "Programmer" || {getText (configFile >> "CfgWeapons" >> _held >> "fieldlink_uiProvider") != ""}}) then {_item = _held;};
};
if (_screen in ["Music","Jammer"]) then {
 private _object = uiNamespace getVariable [["fieldlink_jamming_object","fieldlink_speaker_object"] select (_screen == "Music"),objNull];
 if (!isNull _object) then {
  private _provider = getText (configOf _object >> "fieldlink_uiProvider");
  if (_provider != "") then {_selected = _provider;};
  if (_screen == "Music") then {_item = _object getVariable ["fieldlink_speaker_itemClass",""];};
 };
};
private _itemProvider = getText (configFile >> "CfgWeapons" >> _item >> "fieldlink_uiProvider");
if (_itemProvider != "") then {_selected = _itemProvider;};
if (missionNamespace getVariable ["fieldlink_uiStock"+_screen,false]) then {_selected = "";};
if (_mode == "effective") exitWith {["",_selected] select (_selected != "" && {getNumber (_root >> _selected >> "apiVersion") == 1})};
private _cfg = configNull;
if (_selected != "" && {getNumber (_root >> _selected >> "apiVersion") == 1} && {_screen in ["SR","LR","Phone","Tablet","Music","Programmer","SignalTool","Jammer"]}) then {_cfg = _root >> _selected >> _screen;};
if (_mode == "nativeFunction") exitWith {
 private _fn = getText (_cfg >> "nativeFunction");
 if (!(_screen in ["Tablet","Phone"]) || {getText (_cfg >> "renderer") != "native"}) exitWith {""};
 if (_fn == "" || {isNil {missionNamespace getVariable _fn}} || {!((missionNamespace getVariable [_fn,0]) isEqualType {})}) exitWith {
  [{format ["Fieldlink %1 native provider is unavailable; using HTML",_screen]}] call FIELDLINK_FUNC(main,rptLog);""
 };
 _fn
};
if (_mode == "document") exitWith {
 private _path = getText (_cfg >> "document");
 if (_path != "" && {fileExists _path} && {loadFile _path != ""}) then {loadFile _path} else {loadFile _arg}
};
if (_mode != "layout" || {isNull _arg}) exitWith {false};
private _cleanup = getText (_cfg >> "unloadFunction");
if (_cleanup != "") then {
 private _callbacks = _arg getVariable ["fieldlink_uiProviderCleanup",[]];
 _callbacks pushBackUnique [_screen,_cleanup];_arg setVariable ["fieldlink_uiProviderCleanup",_callbacks];
 if !(_arg getVariable ["fieldlink_uiProviderCleanupHook",false]) then {
  _arg setVariable ["fieldlink_uiProviderCleanupHook",true];
  _arg displayAddEventHandler ["Unload",{["unload","",_this select 0] call FIELDLINK_FUNC(main,uiProvider);}];
 };
};
private _recover = {
// Recovery stays native even when the provider replaces all browser content.
if (_screen == "Tablet" && {_selected != ""} && {isClass _cfg}) then {
 private _reset = _arg getVariable ["fieldlink_uiReset",controlNull];
 if (isNull _reset) then {
  _reset = _arg ctrlCreate ["RscButton",-1];_arg setVariable ["fieldlink_uiReset",_reset];
  _reset ctrlSetText "Use Fieldlink layouts";
  _reset ctrlSetPosition [safeZoneX+safeZoneW*.81,safeZoneY+safeZoneH*.005,safeZoneW*.18,safeZoneH*.03];_reset ctrlCommit 0;
  _reset ctrlAddEventHandler ["ButtonClick",{missionNamespace setVariable ["fieldlink_uiStockTablet",true];["select",""] call FIELDLINK_FUNC(main,uiProvider);["refresh","settings"] call FIELDLINK_FUNC(tablet,ui);}];
 };
};
};
private _fn = getText (_cfg >> "layoutFunction");
if (_fn == "" || {isNil {missionNamespace getVariable _fn}}) exitWith {call _recover;false};
private _code = missionNamespace getVariable _fn;if (!(_code isEqualType {})) exitWith {call _recover;false};
// Recursion is scoped per display and screen. Core construction always precedes the hook.
private _guard = "fieldlink_uiProviderBusy"+_screen;
if (_arg getVariable [_guard,false]) exitWith {false};
_arg setVariable [_guard,true];
private _result = false;
try {_result = [_arg,_screen,_context] call _code;} catch {
 [{format ["Fieldlink UI provider %1/%2 threw an exception",_selected,_screen]}] call FIELDLINK_FUNC(main,rptLog);
};
_arg setVariable [_guard,false];
call _recover;
true
