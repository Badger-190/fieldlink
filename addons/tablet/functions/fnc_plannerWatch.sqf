#include "\z\fieldlink\addons\main\script_function.hpp"
private _curator = getAssignedCuratorLogic player;
if (isNull _curator || {!local _curator} || {_curator getVariable ["fieldlink_plannerHook",false]}) exitWith {};
_curator setVariable ["fieldlink_plannerHook",true];
_curator addEventHandler ["CuratorObjectPlaced",{
 params ["_curator","_logic"];
 if (typeOf _logic != "fieldlink_opBoardPlannerModule") exitWith {};
 [] spawn {uiSleep .1;[] call FIELDLINK_FUNC(tablet,plannerOpen);};
}];
