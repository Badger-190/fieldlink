#include "\z\fieldlink\addons\main\script_function.hpp"
if (([player,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) == "") || {!(( [player,1] call FIELDLINK_FUNC(voice,communication)) select 3)} || {dialog}) exitWith {};
if (!(missionNamespace getVariable ["fieldlink_jamming_visible",false])) then {fieldlink_tool_app = "home";};
fieldlink_jamming_hackView = false;fieldlink_jamming_visible = true;
("fieldlink_detector" call BIS_fnc_rscLayer) cutText ["","PLAIN"];
private _requested = if (!isNil "_this" && {_this isEqualType []}) then {_this param [0,""]} else {""};
if (!(_requested isEqualType "")) then {_requested = "";};
private _item = [player,"SignalTool",_requested] call FIELDLINK_FUNC(main,deviceItem);
missionNamespace setVariable ["fieldlink_uiItemSignalTool",_item];
missionNamespace setVariable ["fieldlink_uiStockSignalTool",false];
[{format ["Fieldlink SignalTool opened with item %1",_item]}] call FIELDLINK_FUNC(main,rptLog);
createDialog "fieldlink_jamming_detectorDialog";
