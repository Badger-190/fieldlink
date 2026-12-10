#include "..\script_component.hpp"
params ["_obj","_phase"];
if (_obj isKindOf "fieldlink_jammer") then {[_obj,_phase] call BIS_fnc_dataTerminalAnimate;};
