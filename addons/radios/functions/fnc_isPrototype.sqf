#include "..\script_component.hpp"
params ["_class"];
_class != "" && {_class == ([_class] call FIELDLINK_FUNC(radios,family))}
