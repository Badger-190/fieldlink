#include "..\script_component.hpp"
params ["_teamColor","_medic","_rto"];
if (_medic) exitWith {"GREEN"};
if (_rto) exitWith {"MAIN"};
_teamColor
