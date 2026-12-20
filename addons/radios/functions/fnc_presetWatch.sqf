#include "\z\fieldlink\addons\main\script_function.hpp"
private _curator = getAssignedCuratorLogic player;
if (isNull _curator || {!local _curator} || {_curator getVariable ["fieldlink_presetHook",false]}) exitWith {};
_curator setVariable ["fieldlink_presetHook",true];
_curator addEventHandler ["CuratorObjectPlaced",{
 params ["_curator","_logic"];
 if (typeOf _logic == "fieldlink_worldRadioZeus") exitWith {
  private _target = attachedTo _logic;
  if (isNull _target && {(curatorMouseOver param [0,""]) == "OBJECT"}) then {_target = curatorMouseOver param [1,objNull];};
  [_logic,_target] spawn {
   params ["_logic","_target"];sleep 0.2;
   if (isNull _target || {!(_target isKindOf "fieldlink_radio_station")}) exitWith {deleteVehicle _logic;cutText ["Place Configure Placed Radio on a Fieldlink SR or LR radio station.","PLAIN DOWN"];};
   ["worldEdit",netId _target,[_logic]] call FIELDLINK_FUNC(radios,request);
  };
 };
 if (typeOf _logic != "fieldlink_radioPresetsZeus") exitWith {};
 [_logic] spawn {params ["_logic"];sleep 0.2;["presetEdit","",[_logic]] call FIELDLINK_FUNC(radios,request);};
}];
