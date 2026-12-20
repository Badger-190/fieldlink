#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {};
private _curator = getAssignedCuratorLogic player;
if (isNull _curator || {!local _curator} || {_curator getVariable ["fieldlink_jamming_placementHook",false]}) exitWith {};
_curator setVariable ["fieldlink_jamming_placementHook",true];
_curator addEventHandler ["CuratorObjectPlaced",{_this call fieldlink_fnc_jamming_zeusDispatch;}];
