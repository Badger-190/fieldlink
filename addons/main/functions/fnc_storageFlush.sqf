#include "\z\fieldlink\addons\main\script_function.hpp"
private _cache = call FIELDLINK_FUNC(main,storageNamespace);
if !(uiNamespace getVariable ["fieldlink_storage_writable",false]) exitWith {systemChat "Fieldlink: save unavailable. Existing file has not been overwritten.";false};
private _rows = (allVariables _cache) apply {[_x,_cache getVariable _x]};
["write","settings",[1,_rows]] call FIELDLINK_FUNC(main,storageFile)
