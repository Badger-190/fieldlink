#include "\z\fieldlink\addons\main\script_function.hpp"
// A custom family must provide its own four side-bound subclasses.
params ["_class","_side"];
private _cfg = configFile >> "CfgWeapons" >> _class;
if (getNumber (_cfg >> "fieldlink_personal") != 1 || {!(_side in [0,1,2,3])}) exitWith {""};
if (getNumber (_cfg >> "fieldlink_personal_side") in [0,1,2,3]) exitWith {_class};
private _bound = (getArray (_cfg >> "fieldlink_personal_variants")) param [_side,""];
if (!(_bound isEqualType "")) exitWith {""};
private _target = configFile >> "CfgWeapons" >> _bound;
if (!isClass _target || {!(_bound isKindOf [_class,configFile >> "CfgWeapons"])} || {getNumber (_target >> "fieldlink_personal") != 1} || {getNumber (_target >> "fieldlink_personal_side") != _side}) exitWith {""};
_bound
