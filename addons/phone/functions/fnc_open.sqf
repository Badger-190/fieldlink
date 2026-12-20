#include "\z\fieldlink\addons\main\script_function.hpp"
if (isNull player || {!alive player} || {dialog} || {([player,"Phone"] call FIELDLINK_FUNC(main,deviceItem) == "")}) exitWith {false};
if (!(([player] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {false};
FIELDLINK_VAR(phone,page) = "home";
private _requested = if (!isNil "_this" && {_this isEqualType []}) then {_this param [0,""]} else {""};
if (!(_requested isEqualType "")) then {_requested = "";};
private _item = [player,"Phone",_requested] call FIELDLINK_FUNC(main,deviceItem);
missionNamespace setVariable ["fieldlink_uiItemPhone",_item];
missionNamespace setVariable ["fieldlink_uiStockPhone",false];
[{format ["Fieldlink Phone opened with item %1",_item]}] call FIELDLINK_FUNC(main,rptLog);
createDialog FIELDLINK_QVAR(phone,dialog);
true
