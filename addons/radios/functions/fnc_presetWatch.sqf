#include "..\script_component.hpp"
private _curator = getAssignedCuratorLogic player;
if (isNull _curator || {!local _curator} || {_curator getVariable ["fieldlink_presetHook",false]}) exitWith {};
_curator setVariable ["fieldlink_presetHook",true];
_curator addEventHandler ["CuratorObjectPlaced",{
 params ["_curator","_logic"];
 if (typeOf _logic != "fieldlink_radioPresetsZeus") exitWith {};
 [_logic] spawn {params ["_logic"];sleep 0.2;["presetEdit","",[_logic]] call FIELDLINK_FUNC(radios,request);};
}];
