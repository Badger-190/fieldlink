#include "..\script_component.hpp"
// Called by the client tick. Wait for ACE initialization; class registration survives respawn.
if (!hasInterface || {missionNamespace getVariable ["fieldlink_personal_aceReady",false]} || {isNil "ace_interact_menu_fnc_createAction"} || {isNil "ace_interact_menu_fnc_addActionToClass"}) exitWith {};
fieldlink_personal_aceReady = true;
private _root = ["fieldlink_personal_menu","Personal Rescue Beacon","",{}, {
 alive _player && {!(_player getVariable ["ACE_isUnconscious",false])} && {
  !isNull (_player getVariable ["fieldlink_personal_belt",objNull]) || {
   (items _player findIf {getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal") == 1}) >= 0
  }
 }
}] call ace_interact_menu_fnc_createAction;
["CAManBase",1,["ACE_SelfActions"],_root,true] call ace_interact_menu_fnc_addActionToClass;
{
 private _color = _x;
 private _base = "fieldlink_personal_"+_color;
 private _classes = [_base];
 for "_i" from 0 to 3 do {_classes pushBack format ["%1_%2",_base,_i];};
 {
  private _class = _x;
  {
   _x params ["_verb","_prefix"];
   private _statement = compile format ["[_player,'%1',objNull,'%2'] remoteExecCall ['fieldlink_fnc_beacon_personalServer',2];",_verb,_class];
   private _condition = compile format ["alive _player && {!(_player getVariable ['ACE_isUnconscious',false])} && {isNull objectParent _player} && {'%1' in items _player}%2",_class," && {isNull (_player getVariable ['fieldlink_personal_belt',objNull])}"];
   private _action = ["fieldlink_personal_"+_verb+"_"+_class,_prefix,getText (configFile >> "CfgWeapons" >> _class >> "picture"),_statement,_condition] call ace_interact_menu_fnc_createAction;
   ["CAManBase",1,["ACE_SelfActions","fieldlink_personal_menu"],_action,true] call ace_interact_menu_fnc_addActionToClass;
  } forEach [["ground","Place on ground"],["belt","Attach to belt"]];
 } forEach _classes;
} forEach ["green","grey"];
{
 _x params ["_verb","_label","_extra"];
 // Directly under Main Actions for deployed objects, not Equipment.
 private _statement = compile format ["[_player,'%1',_target] remoteExecCall ['fieldlink_fnc_beacon_personalServer',2];",_verb];
 private _condition = compile (format ["alive _player && {!(_player getVariable ['ACE_isUnconscious',false])} && {alive _target} && {_player distance _target <= %1} && {!isObjectHidden _target} && {isNull attachedTo _target || {attachedTo _target isEqualTo _player} || {!alive attachedTo _target}} && {(_target getVariable ['fieldlink_beacon_lock',[]]) isEqualTo []}",FIELDLINK_PERSONAL_INTERACTION_RANGE]+_extra);
 private _action = ["fieldlink_personal_object_"+_verb,_label,"",_statement,_condition] call ace_interact_menu_fnc_createAction;
 ["fieldlink_personal_beacon",0,["ACE_MainActions"],_action,true] call ace_interact_menu_fnc_addActionToClass;
 if (_verb != "attach") then {
  private _selfStatement = compile format ["[_player,'%1',_player getVariable ['fieldlink_personal_belt',objNull]] remoteExecCall ['fieldlink_fnc_beacon_personalServer',2];",_verb];
  private _selfCondition = compile ("private _target = _player getVariable ['fieldlink_personal_belt',objNull];alive _player && {!(_player getVariable ['ACE_isUnconscious',false])} && {!isNull _target} && {alive _target} && {attachedTo _target isEqualTo _player} && {(_target getVariable ['fieldlink_beacon_lock',[]]) isEqualTo []}"+_extra);
  private _selfAction = ["fieldlink_personal_belt_"+_verb,(["Start signal","Stop signal","Toggle red light","Pack to inventory","Place on ground"] select (["activate","stop","red","pickup","move"] find _verb)),"",_selfStatement,_selfCondition] call ace_interact_menu_fnc_createAction;
  ["CAManBase",1,["ACE_SelfActions","fieldlink_personal_menu"],_selfAction,true] call ace_interact_menu_fnc_addActionToClass;
 };
} forEach [
 ["activate","Activate rescue signal"," && {!(_target getVariable ['fieldlink_beacon_active',false])}"],
 ["stop","Stop rescue signal"," && {_target getVariable ['fieldlink_beacon_active',false]}"],
 ["red","Toggle red SOS flash",""],
 ["pickup","Pack into inventory",""],
 ["attach","Attach to belt"," && {isNull attachedTo _target} && {isNull objectParent _player} && {isNull (_player getVariable ['fieldlink_personal_belt',objNull])}"],
 ["move","Place / move on ground"," && {isNull objectParent _player}"]
];
