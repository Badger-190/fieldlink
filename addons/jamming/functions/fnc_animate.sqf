#include "..\script_component.hpp"
params ["_obj","_phase"];
if (_obj isKindOf "fieldlink_jammer" && {getNumber (configOf _obj >> "fieldlink_jamming_terminalAnimation") == 1}) then {[_obj,_phase] call BIS_fnc_dataTerminalAnimate;};
