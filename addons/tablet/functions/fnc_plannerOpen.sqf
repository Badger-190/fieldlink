#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_source",[]],["_attribute",controlNull]];
private _parent = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (!isNull _parent && {_parent getVariable ["planner",false]}) exitWith {};
uiNamespace setVariable ["fieldlink_plannerParent",_parent];
uiNamespace setVariable ["fieldlink_plannerSource",_source];
uiNamespace setVariable ["fieldlink_plannerAttribute",_attribute];
private _base = if (!isNull _attribute) then {ctrlParent _attribute} else {if (!isNull _parent) then {_parent} else {if (is3DEN) then {findDisplay 313} else {if (!isNull findDisplay 312) then {findDisplay 312} else {findDisplay 46}}}};
[{format ["Fieldlink Op Board planner opened: Eden=%1 moduleDraft=%2",is3DEN,!isNull _attribute]}] call FIELDLINK_FUNC(main,rptLog);
_base createDisplay "fieldlink_opBoardPlanner";
