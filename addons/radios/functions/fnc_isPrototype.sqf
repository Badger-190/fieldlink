#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_class"];
_class != "" && {_class == ([_class] call FIELDLINK_FUNC(radios,family))}
