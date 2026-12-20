#include "\z\fieldlink\addons\main\script_function.hpp"
private _cache = uiNamespace getVariable ["fieldlink_storage_cache",locationNull];
if (!isNull _cache) exitWith {_cache};
_cache = createLocation ["NameLocal",[0,0,0],0,0];
uiNamespace setVariable ["fieldlink_storage_cache",_cache];
private _loaded = ["read","settings"] call FIELDLINK_FUNC(main,storageFile);
private _valid = (_loaded select 0) == "ok" && {(_loaded select 1) isEqualType []} && {count (_loaded select 1) == 2} && {((_loaded select 1) select 0) isEqualTo 1} && {((_loaded select 1) select 1) isEqualType []};
if (_valid) then {
 private _rows = (_loaded select 1) select 1;
 _valid = (_rows findIf {!(_x isEqualType []) || {count _x != 2} || {!((_x select 0) isEqualType "")} || {((_x select 0) find "fieldlink_") != 0}}) < 0;
 if (_valid) then {{_cache setVariable _x;} forEach _rows;};
};
private _missing = (_loaded select 0) == "missing";
uiNamespace setVariable ["fieldlink_storage_writable",_valid || _missing];
if (_missing) then {
 // Read-only migration. Existing Arma profile values are never deleted.
 {if ((_x find "fieldlink_") == 0) then {_cache setVariable [_x,profileNamespace getVariable _x];};} forEach allVariables profileNamespace;
} else {
 if (!_valid) then {systemChat "Fieldlink: save file could not be loaded. Existing file preserved; saving is disabled for this session.";};
};
_cache
