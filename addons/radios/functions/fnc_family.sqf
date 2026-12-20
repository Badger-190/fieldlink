#include "\z\fieldlink\addons\main\script_function.hpp"
// Equipment family is separate from the canonical SR/LR band used by transport.
params ["_class"];
if ((_class find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0) exitWith {FIELDLINK_LR_BASE};
private _cfg = configFile >> "CfgWeapons" >> _class;
private _band = getText (_cfg >> FIELDLINK_QVAR(radios,base));
if (!(isClass _cfg) || {getNumber (_cfg >> FIELDLINK_QVAR(radios,item)) != 1} || {!(_band in FIELDLINK_RADIO_BASES)}) exitWith {""};
private _family = getText (_cfg >> FIELDLINK_QVAR(radios,family));
if (_family == "") then {_family = _band;};
private _parent = configFile >> "CfgWeapons" >> _family;
if (!isClass _parent || {getNumber (_parent >> FIELDLINK_QVAR(radios,item)) != 1} || {getText (_parent >> FIELDLINK_QVAR(radios,base)) != _band}) exitWith {""};
if (_class != _family) then {
 private _prefix = _family+"_";private _suffix = _class select [count _prefix];
 if ((_class find _prefix) != 0 || {_suffix == ""} || {((toArray _suffix) findIf {_x < 48 || {_x > 57}}) >= 0} || {parseNumber _suffix < 1 || {parseNumber _suffix > FIELDLINK_RADIO_POOL}}) then {_family = "";};
};
_family
