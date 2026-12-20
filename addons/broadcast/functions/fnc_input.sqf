#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_held"];
fieldlink_broadcast_held = _held;
if (!_held) then {FIELDLINK_EXTENSION callExtension "broadcast_mic 0";};
true
