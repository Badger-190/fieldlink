#include "..\script_component.hpp"
// Mutate the supplied equipment array, never the unit or stored radio settings.
params ["_array"];
{
    if (_x isEqualType []) then {[_x] call FIELDLINK_FUNC(radios,normalizeLoadout);} else {
        if (_x isEqualType "" && {getNumber (configFile >> "CfgWeapons" >> _x >> FIELDLINK_QVAR(radios,item)) == 1}) then {
            _array set [_forEachIndex,([_x] call FIELDLINK_FUNC(radios,base))];
        };
    };
} forEach _array;
