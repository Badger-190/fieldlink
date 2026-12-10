#include "..\script_component.hpp"
params ["_class"];
if ((_class find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0) exitWith {FIELDLINK_LR_BASE};
getText (configFile >> "CfgWeapons" >> _class >> FIELDLINK_QVAR(radios,base))
