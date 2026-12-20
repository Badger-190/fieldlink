#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_class"];
if ((_class find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0) exitWith {
    private _station = if (hasInterface) then {[player] call FIELDLINK_FUNC(radios,vehicleStation)} else {[]};
    if (_station isEqualTo []) then {"Vehicle Crew Long Range"} else {"Vehicle LR - " + (_station select 2)}
};
getText (configFile >> "CfgWeapons" >> _class >> "displayName")
