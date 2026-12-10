#include "..\script_component.hpp"
params ["_class"];
[FIELDLINK_RADIO_MAX_CHANNEL,FIELDLINK_LR_MAX_CHANNEL] select (([_class] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE)
