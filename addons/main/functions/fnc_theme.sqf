#include "\z\fieldlink\addons\main\script_function.hpp"
// Versioned, data-only client appearance API. No theme scripts or replacement controls.
params [["_mode","data"],["_key",""],["_fallback",""]];
private _root = configFile >> "CfgFieldlinkThemes";
if (_mode == "list") exitWith {
 private _rows = [["","Built-in appearance"]];
 private _names = ("getNumber (_x >> 'apiVersion') == 1" configClasses _root) apply {configName _x};_names sort true;
 {private _label = getText (_root >> _x >> "displayName");_rows pushBack [_x,[_label,_x] select (_label == "")];} forEach _names;_rows
};
private _store = call FIELDLINK_FUNC(main,storageNamespace);
private _selected = _store getVariable ["fieldlink_uiTheme",""];
if (_mode == "select") exitWith {
 if (!(_key isEqualType "") || {count _key > 128} || {_key != "" && {!isClass (_root >> _key) || {getNumber (_root >> _key >> "apiVersion") != 1}}}) exitWith {false};
 _store setVariable ["fieldlink_uiTheme",_key];call FIELDLINK_FUNC(main,storageFlush);
 uiNamespace setVariable ["fieldlink_themeCache",[]];
 [{format ["Fieldlink UI theme selected: %1",_key]}] call FIELDLINK_FUNC(main,rptLog);true
};
private _cache = uiNamespace getVariable ["fieldlink_themeCache",[]];
if (_cache isEqualTo [] || {(_cache select 0) != _selected}) then {
 private _cfg = if (_selected == "") then {configNull} else {_root >> _selected};private _data = createHashMap;
 if (_selected != "" && {isClass _cfg} && {getNumber (_cfg >> "apiVersion") == 1}) then {
  _data set ["id",_selected];
  {
   private _value = getText (_cfg >> _x);
   if (count _value == 7 && {_value select [0,1] == "#"} && {((toArray toLower (_value select [1])) findIf {!(_x in toArray "0123456789abcdef")}) < 0}) then {_data set [_x,_value];};
  } forEach ["ink","muted","edge","accent","surface","panel","button","radioInk"];
  {
   private _value = getText (_cfg >> _x);
   if (_value != "" && {fileExists _value}) then {_data set [_x,_value];};
  } forEach ["tabletTexture","srTexture","lrTexture","programmerTexture"];
  {
   private _value = getText (_cfg >> _x);
   if (_value != "" && {count _value <= 80} && {((toArray _value) findIf {!(_x in toArray "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 _-")}) < 0}) then {
    if (_x == "browserFont" || {isClass (configFile >> "CfgFontFamilies" >> _value)}) then {_data set [_x,_value];};
   };
  } forEach ["browserFont","nativeFont","radioFont"];
 };
 _cache = [_selected,_data];uiNamespace setVariable ["fieldlink_themeCache",_cache];
};
private _data = _cache select 1;
if (_mode == "value") exitWith {_data getOrDefault [_key,_fallback]};
if (_mode == "color") exitWith {
 private _hex = _data getOrDefault [_key,""];if (_hex == "") exitWith {_fallback};
 private _digits = "0123456789abcdef";private _rgb = [];
 for "_i" from 0 to 2 do {private _s = toLower (_hex select [1+_i*2,2]);_rgb pushBack (((_digits find (_s select [0,1]))*16+(_digits find (_s select [1,1])))/255);};
 _rgb+[1]
};
// Arrays only, matching the browser bridge serializer.
[_data getOrDefault ["id",""],(["ink","muted","edge","accent","surface","panel","button","browserFont"] apply {[_x,_data getOrDefault [_x,""]]})]
