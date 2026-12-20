#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure policy, shared with offline tests. Caller enforces side and equipment.
params ["_view","_kind","_ownTeam","_targetRole"];
if (_kind == "member") exitWith {_ownTeam && {_view in ["Infantryman","Squad Leader","Platoon Leader"]}};
if (_ownTeam) exitWith {false};
switch (_view) do {
 case "Battlefield Commander": {_targetRole in ["Squad Leader","Platoon Leader","Vehicle Commander","Squadron Commander","Flight Commander","Battlefield Commander"]};
 case "Platoon Leader": {_targetRole in ["Squad Leader","Battlefield Commander"]};
 case "Squad Leader": {_targetRole in ["Squad Leader","Platoon Leader"]};
 default {false};
}
