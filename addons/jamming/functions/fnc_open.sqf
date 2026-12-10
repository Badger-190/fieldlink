#include "..\script_component.hpp"
if (!("fieldlink_signal_detector" in items player) || {!(( [player,1] call FIELDLINK_FUNC(voice,communication)) select 3)} || {dialog}) exitWith {};
if (!(missionNamespace getVariable ["fieldlink_jamming_visible",false])) then {fieldlink_tool_app = "home";};
fieldlink_jamming_hackView = false;fieldlink_jamming_visible = true;
("fieldlink_detector" call BIS_fnc_rscLayer) cutText ["","PLAIN"];
createDialog "fieldlink_jamming_detectorDialog";
