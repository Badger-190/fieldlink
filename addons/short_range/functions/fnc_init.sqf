#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
[FIELDLINK_RADIO_CATEGORY,"openRadio","Open short-range radio",{[FIELDLINK_RADIO_BASE] call FIELDLINK_FUNC(short_range,open)}, {},[FIELDLINK_KEY_P,[false,true,false]]] call CBA_fnc_addKeybind;
