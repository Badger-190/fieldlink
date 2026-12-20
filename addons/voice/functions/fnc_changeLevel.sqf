#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_step", 0, [0]]];
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {true};
FIELDLINK_VAR(voice,level) = ((FIELDLINK_VAR(voice,level) + _step) max 0) min 3;
(FIELDLINK_QVAR(voice,volumeHUD) call BIS_fnc_rscLayer) cutRsc [FIELDLINK_QVAR(voice,volumeHUD), "PLAIN", 0, false];
true
