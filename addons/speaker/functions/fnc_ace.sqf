#include "\z\fieldlink\addons\main\script_function.hpp"
// Optional ACE integration, registered once on classes so it survives respawn.
if (!hasInterface || {missionNamespace getVariable ["fieldlink_speaker_aceReady",false]} || {isNil "ace_interact_menu_fnc_createAction"} || {isNil "ace_interact_menu_fnc_addActionToClass"}) exitWith {};
fieldlink_speaker_aceReady = true;
private _root = ["fieldlink_speaker_menu","BBB Speaker","",{}, {
 alive _player && {!(_player getVariable ["ACE_isUnconscious",false])} && {
  (items _player findIf {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_speaker_class") != ""}) >= 0 || {
   (attachedObjects _player findIf {_x isKindOf "fieldlink_speaker_charge6"}) >= 0
  } || {!isNull objectParent _player}
 }
}] call ace_interact_menu_fnc_createAction;
["CAManBase",1,["ACE_SelfActions","ACE_Equipment"],_root,true] call ace_interact_menu_fnc_addActionToClass;
{
 private _class = "fieldlink_speaker_item_"+_x;
 private _name = getText (configFile >> "CfgWeapons" >> _class >> "displayName");
 {
  _x params ["_verb","_label"];
  private _statement = compile format ["[_player,objNull,'%1','%2'] remoteExecCall ['fieldlink_fnc_speaker_server',2];",_verb,_class];
  private _condition = compile format ["alive _player && {isNull objectParent _player} && {'%1' in items _player} && {(attachedObjects _player findIf {_x isKindOf 'fieldlink_speaker_charge6'}) < 0}",_class];
  private _action = ["fieldlink_"+_class+_verb,_label+_name,"",_statement,_condition] call ace_interact_menu_fnc_createAction;
  ["CAManBase",1,["ACE_SelfActions","ACE_Equipment","fieldlink_speaker_menu"],_action,true] call ace_interact_menu_fnc_addActionToClass;
 } forEach [["deployGround","Place on ground: "],["deployBelt","Attach to rear belt: "]];
} forEach ["black","gray","pink","blue","purple","red","orange"];
{
 _x params ["_verb","_label"];
 private _statement = compile format ["private _speaker = (attachedObjects _player select {_x isKindOf 'fieldlink_speaker_charge6'}) param [0,objNull];if ('%1' == 'open') then {['open',_speaker] call fieldlink_fnc_speaker_ui;} else {[_player,_speaker,'%1'] remoteExecCall ['fieldlink_fnc_speaker_server',2];};",_verb];
 private _condition = {alive _player && {(attachedObjects _player findIf {_x isKindOf "fieldlink_speaker_charge6"}) >= 0}};
 private _action = ["fieldlink_speaker_belt_"+_verb,_label,"",_statement,_condition] call ace_interact_menu_fnc_createAction;
 ["CAManBase",1,["ACE_SelfActions","ACE_Equipment","fieldlink_speaker_menu"],_action,true] call ace_interact_menu_fnc_addActionToClass;
} forEach [["open","Open music controls"],["pause","Pause"],["off","Turn off"],["ground","Place on ground"],["pack","Pack to inventory"]];
private _radio = ["fieldlink_vehicle_music","Vehicle music radio","",{["open",vehicle _player] call fieldlink_fnc_speaker_ui;},{private _v = vehicle _player;alive _player && {_v != _player} && {_v isKindOf "LandVehicle" || {_v isKindOf "Air"} || {_v isKindOf "Ship"}}}] call ace_interact_menu_fnc_createAction;
["CAManBase",1,["ACE_SelfActions","ACE_Equipment","fieldlink_speaker_menu"],_radio,true] call ace_interact_menu_fnc_addActionToClass;
private _objectAction = ["fieldlink_speaker_open","BBB music controls","",{["open",_target] call fieldlink_fnc_speaker_ui;},{alive _player && {alive _target} && {_player distance _target <= 5}}] call ace_interact_menu_fnc_createAction;
["fieldlink_speaker_charge6",0,[],_objectAction,true] call ace_interact_menu_fnc_addActionToClass;

// Accessible without owning a speaker, tablet or vehicle, including other players' belt speakers.
private _listening = ["fieldlink_nearby_music","Nearby Music","",{["nearby"] call fieldlink_fnc_speaker_ui;},{
 alive _player && {!(_player getVariable ["ACE_isUnconscious",false])} && {(fieldlink_speaker_objects findIf {!isNull _x && {alive _x} && {_x distance _player <= 200} && {_x getVariable ["fieldlink_speaker_playing",false]}}) >= 0}
}] call ace_interact_menu_fnc_createAction;
["CAManBase",1,["ACE_SelfActions","ACE_Equipment"],_listening,true] call ace_interact_menu_fnc_addActionToClass;
