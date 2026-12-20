#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_value"];
if (!(_value isEqualType []) || {count _value != 3}) exitWith {[0,0,3]};
_value params ["_ring","_vibration","_volume"];
if (!(_ring in [0,1,2]) || {!(_vibration in [0,1])} || {!(_volume in [0,1,2,3,4,5])}) exitWith {[0,0,3]};
+_value
