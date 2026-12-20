#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
[FIELDLINK_RADIO_CATEGORY,"openLongRadio","Open long-range radio",{[FIELDLINK_LR_BASE] call FIELDLINK_FUNC(short_range,open)}, {},[FIELDLINK_KEY_P,[false,false,true]]] call CBA_fnc_addKeybind;
