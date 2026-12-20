#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_mode",["_name",""]];
private _cache = call FIELDLINK_FUNC(main,storageNamespace);
private _names = _cache getVariable ["fieldlink_tablet_saveNames",[]];
if !(_names isEqualType [] && {_names isEqualTypeAll ""} && {count _names <= 128}) then {_names = [];};
if (_mode == "list") exitWith {["saveProfiles",_names] call FIELDLINK_FUNC(tablet,web);};
if !(_name isEqualType "" && {count _name > 0} && {count _name <= 48} && {(toArray _name findIf {_x < 32 || {_x > 126}}) < 0}) exitWith {["status","Use a save name of 1-48 plain-text characters."] call FIELDLINK_FUNC(tablet,web);};
if !(uiNamespace getVariable ["fieldlink_storage_writable",false]) exitWith {["status","Local save storage is unavailable; existing files were preserved."] call FIELDLINK_FUNC(tablet,web);};
if (_mode == "save") exitWith {
 if (count _names >= 128 && {!(_name in _names)}) exitWith {["status","Maximum 128 named tablet saves."] call FIELDLINK_FUNC(tablet,web);};
 private _profile = [[2,fieldlink_tablet_role,fieldlink_tablet_prefs,fieldlink_tablet_access select 1,fieldlink_tablet_access select 3]] call FIELDLINK_FUNC(tablet,profile);
 if (_profile isEqualTo []) exitWith {};
 private _rows = ((allVariables _cache) select {(_x find "fieldlink_tablet_") == 0 && {_x != "fieldlink_tablet_savenames"}}) apply {[_x,_cache getVariable _x]};
 _rows = _rows select {!((_x select 0) in ["fieldlink_tablet_profile",toLower ("fieldlink_tablet_squadProfile_"+fieldlink_tablet_role)])};
 _rows append [["fieldlink_tablet_profile",_profile],[toLower ("fieldlink_tablet_squadProfile_"+fieldlink_tablet_role),[fieldlink_tablet_squadDraft] call FIELDLINK_FUNC(tablet,squadValidate)]];
 if !(["write","tablet-"+_name,[1,_rows]] call FIELDLINK_FUNC(main,storageFile)) exitWith {["status","Tablet save failed; check the storage error."] call FIELDLINK_FUNC(tablet,web);};
 _names pushBackUnique _name;_cache setVariable ["fieldlink_tablet_saveNames",_names];
 if (call FIELDLINK_FUNC(main,storageFlush)) then {["status","Tablet saved as "+_name+"."] call FIELDLINK_FUNC(tablet,web);} else {["status","File saved, but the save list could not be updated. Retry saving."] call FIELDLINK_FUNC(tablet,web);};
 ["list"] call FIELDLINK_FUNC(tablet,saves);
};
if (_mode == "load" && {_name in _names}) then {
 private _file = ["read","tablet-"+_name] call FIELDLINK_FUNC(main,storageFile);
 private _data = _file select 1;
 if ((_file select 0) != "ok" || {!(_data isEqualType [])} || {count _data != 2} || {(_data select 0) isNotEqualTo 1} || {!((_data select 1) isEqualType [])}) exitWith {["status","Tablet save is missing or damaged; current settings unchanged."] call FIELDLINK_FUNC(tablet,web);};
 private _rows = _data select 1;
 if ((_rows findIf {!(_x isEqualType []) || {count _x != 2} || {!((_x select 0) isEqualType "")} || {((_x select 0) find "fieldlink_tablet_") != 0} || {toLower (_x select 0) == "fieldlink_tablet_savenames"}}) >= 0) exitWith {};
 private _i = _rows findIf {(_x select 0) == "fieldlink_tablet_profile"};
 if (_i < 0 || {([(_rows select _i) select 1] call FIELDLINK_FUNC(tablet,profile)) isEqualTo []}) exitWith {["status","Invalid tablet profile; current settings unchanged."] call FIELDLINK_FUNC(tablet,web);};
 {if ((_x find "fieldlink_tablet_") == 0 && {_x != "fieldlink_tablet_savenames"}) then {_cache setVariable [_x,nil];};} forEach allVariables _cache;
 {_cache setVariable _x;} forEach _rows;
 ["restore"] call FIELDLINK_FUNC(tablet,action);
};
