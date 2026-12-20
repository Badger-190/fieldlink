#include "\z\fieldlink\addons\main\script_function.hpp"
// Mutate the supplied equipment array, never the unit or stored radio settings.
params ["_array"];
{
    if (_x isEqualType []) then {[_x] call FIELDLINK_FUNC(radios,normalizeLoadout);} else {
        if (_x isEqualType "" && {getNumber (configFile >> "CfgWeapons" >> _x >> FIELDLINK_QVAR(radios,item)) == 1}) then {
            private _family = [_x] call FIELDLINK_FUNC(radios,family);
            if (_family != "") then {_array set [_forEachIndex,_family];};
        };
        if (_x isEqualType "" && {getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal") == 1}) then {
            private _base = getText (configFile >> "CfgWeapons" >> _x >> "baseWeapon");
            if (_base != "" && {isClass (configFile >> "CfgWeapons" >> _base)}) then {_array set [_forEachIndex,_base];};
        };
    };
} forEach _array;
