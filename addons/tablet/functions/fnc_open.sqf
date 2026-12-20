#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player} || {!alive player} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {dialog}) exitWith {false};
private _requested = if (!isNil "_this" && {_this isEqualType []}) then {_this param [0,""]} else {""};
if (!(_requested isEqualType "")) then {_requested = "";};
private _item = [player,"Tablet",_requested] call FIELDLINK_FUNC(main,deviceItem);
missionNamespace setVariable ["fieldlink_uiItemTablet",_item];
missionNamespace setVariable ["fieldlink_uiStockTablet",false];
[{format ["Fieldlink Tablet opened with item %1",_item]}] call FIELDLINK_FUNC(main,rptLog);
createDialog "fieldlink_tablet_dialog";
true
