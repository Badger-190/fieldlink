#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {};
if (!isNil "ace_interact_menu_fnc_createAction") exitWith {
 if (missionNamespace getVariable ["fieldlink_infantryPhone_ace",false]) exitWith {};
 missionNamespace setVariable ["fieldlink_infantryPhone_ace",true];
 private _pickup = ["fieldlink_infantryPhone_pickup","Pick up infantry phone","",{
  [_player,"pickup",_target] remoteExecCall [FIELDLINK_QFUNC(voice,infantryPhoneServer),2];
 },{([_player,_target] call FIELDLINK_FUNC(voice,infantryPhoneEligible)) && {isNull (_target getVariable ["fieldlink_infantryPhone_user",objNull])}}] call ace_interact_menu_fnc_createAction;
 ["LandVehicle",0,["ACE_MainActions"],_pickup,true] call ace_interact_menu_fnc_addActionToClass;
 private _hangup = ["fieldlink_infantryPhone_hangup","Hang up infantry phone","",{
  [_player,"hangup"] remoteExecCall [FIELDLINK_QFUNC(voice,infantryPhoneServer),2];
 },{!isNull (_player getVariable ["fieldlink_infantryPhone_vehicle",objNull])}] call ace_interact_menu_fnc_createAction;
 ["CAManBase",1,["ACE_SelfActions"],_hangup,true] call ace_interact_menu_fnc_addActionToClass;
};
// Vanilla fallback stays local to the nearby player's action list, including after respawn.
if (!(player getVariable ["fieldlink_infantryPhone_actions",false])) then {
 player setVariable ["fieldlink_infantryPhone_actions",true];
 player addAction ["Pick up infantry phone",{params ["_target","_caller"];[_caller,"pickup",_caller getVariable ["fieldlink_infantryPhone_near",objNull]] remoteExecCall [FIELDLINK_QFUNC(voice,infantryPhoneServer),2];},nil,1.5,true,true,"","!isNull (_this getVariable ['fieldlink_infantryPhone_near',objNull]) && {isNull (_this getVariable ['fieldlink_infantryPhone_vehicle',objNull])}"];
 player addAction ["Hang up infantry phone",{params ["_target","_caller"];[_caller,"hangup"] remoteExecCall [FIELDLINK_QFUNC(voice,infantryPhoneServer),2];},nil,1.5,true,true,"","!isNull (_this getVariable ['fieldlink_infantryPhone_vehicle',objNull])"];
};
private _near = (nearestObjects [player,["LandVehicle"],30]) select {isNull (_x getVariable ["fieldlink_infantryPhone_user",objNull]) && {[player,_x] call FIELDLINK_FUNC(voice,infantryPhoneEligible)}};
player setVariable ["fieldlink_infantryPhone_near",_near param [0,objNull]];
