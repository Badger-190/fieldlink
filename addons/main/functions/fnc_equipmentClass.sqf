#include "\z\fieldlink\addons\main\script_function.hpp"
// Resolve an inherited deployed-object property, constrained to its supported base.
params ["_cfg","_property","_base",["_class","",[""]]];
if (_class == "") then {_class = getText (_cfg >> _property);};
if (_class == "") exitWith {_base};
if (!isClass (configFile >> "CfgVehicles" >> _class) || {!(_class isKindOf [_base,configFile >> "CfgVehicles"])}) exitWith {
 [{format ["Fieldlink invalid %1 on %2: %3; using %4",_property,configName _cfg,_class,_base]}] call FIELDLINK_FUNC(main,rptLog);
 _base
};
_class
