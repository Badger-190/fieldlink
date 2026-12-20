#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d","_state"];
if (isNull _d) exitWith {};
_d setVariable ["directional",_state select 7];
_d setVariable ["bearing",_state select 3];
(_d displayCtrl 15507) ctrlSetText ([_state select 4] call FIELDLINK_FUNC(radios,formatChannel));
(_d displayCtrl 15508) ctrlSetText ([_state select 5] call FIELDLINK_FUNC(radios,formatChannel));
(_d displayCtrl 15510) ctrlSetText str ((_state select 2)/1000);
["preview",_d] call fieldlink_fnc_jamming_action;
