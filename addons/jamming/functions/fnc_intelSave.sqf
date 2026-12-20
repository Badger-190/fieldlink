#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_d"];
if (_d getVariable ["recording",false] || {_d getVariable ["uploading",false]}) exitWith {};
private _choice = if (_d getVariable ["recorded",false]) then {"@recording"} else {ctrlText (_d displayCtrl 15804)};
["intelSave",_d getVariable ["target",objNull],[ctrlText (_d displayCtrl 15801),ctrlText (_d displayCtrl 15802),_choice]] call fieldlink_fnc_jamming_request;
_d closeDisplay 2;
