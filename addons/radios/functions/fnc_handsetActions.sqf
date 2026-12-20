#include "\z\fieldlink\addons\main\script_function.hpp"
// CBA PFHs pass [arguments, handle]; action calls pass a string mode.
private _args = if (_this isEqualType [] && {(_this param [0,0]) isEqualType ""}) then {_this} else {[]};
_args params [["_mode","tick",[""]],["_target",objNull,[objNull]],["_person",player,[objNull]]];
if (_mode == "children") exitWith {
 private _children = [];
 {
  _x params ["_key","_label","_band"];
  if (_target != _person && {_person distance _target <= 3} && {!(_target isKindOf "CAManBase") || {!alive _target} || {_band == 1}}) then {
   private _action = ["fieldlink_handset_"+str _forEachIndex,"Use "+_label+" handset","",{params ["_target","_player","_key"];[_player,"take",_key] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];},{true},{},_key] call ace_interact_menu_fnc_createAction;
   _children pushBack [_action,[],_target];
  };
 } forEach (_target getVariable ["fieldlink_worldEntries",[]]);
 _children
};
if (!hasInterface || {isNull player}) exitWith {};
// Bind to actual nearby station instances: addActionToObject also compiles ACE's config menu.
// This does not depend on inherited class-event delivery or server emitter metadata.
private _stations = nearestObjects [player,["fieldlink_radio_station"],4];
{
 private _station = _x;
 if (!isNil "ace_interact_menu_fnc_addActionToObject" && {!(_station getVariable ["fieldlink_handsetAce",false])}) then {
  private _action = ["fieldlink_stationHandset","Pick up radio handset","",{
   params ["_target","_player"];[_player,"take","placed:"+netId _target] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];
  },{alive _player && {damage _target < 1} && {isNull objectParent _player} && {(_player getVariable ["fieldlink_handset",[]]) isEqualTo []}}, {}, [], {
   private _point = _target selectionPosition "interaction";
   if (_point isEqualTo [0,0,0]) then {_point = boundingCenter _target;};
   _point
  },3] call ace_interact_menu_fnc_createAction;
  [_station,0,[],_action] call ace_interact_menu_fnc_addActionToObject;
  _station setVariable ["fieldlink_handsetAce",true];
  [{format ["Fieldlink station ACE bound: %1 position=%2",typeOf _station,_station selectionPosition "interaction"]}] call FIELDLINK_FUNC(main,rptLog);
 };
 // Keep a scroll action on the station itself even with ACE loaded.
 if (!(_station getVariable ["fieldlink_handsetScroll",false])) then {
  _station addAction ["Pick up radio handset",{params ["_target","_caller"];[_caller,"take","placed:"+netId _target] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];},nil,1.5,true,true,"","alive _this && {damage _target < 1} && {isNull objectParent _this} && {(_this getVariable ['fieldlink_handset',[]]) isEqualTo []}",3];
  _station setVariable ["fieldlink_handsetScroll",true];
 };
} forEach _stations;
if (!isNil "ace_interact_menu_fnc_createAction") exitWith {
 if (missionNamespace getVariable ["fieldlink_handsetActions",false]) exitWith {};
 missionNamespace setVariable ["fieldlink_handsetActions",true];
 private _root = ["fieldlink_handsets","Radio handsets","",{},{_target != _player && {(_target getVariable ["fieldlink_worldEntries",[]]) isNotEqualTo []}},{params ["_target","_player"];["children",_target,_player] call FIELDLINK_FUNC(radios,handsetActions);}] call ace_interact_menu_fnc_createAction;
 ["CAManBase",0,["ACE_MainActions"],_root,true] call ace_interact_menu_fnc_addActionToClass;
 // Props do not necessarily define ACE_MainActions. Register a visible root on them.
 {[_x,0,[],_root,true] call ace_interact_menu_fnc_addActionToClass;} forEach ["WeaponHolder","GroundWeaponHolder","WeaponHolderSimulated","Bag_Base"];
 private _release = ["fieldlink_handsetRelease","Hang up radio handset","",{[_player,"release"] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];},{(_player getVariable ["fieldlink_handset",[]]) isNotEqualTo []}] call ace_interact_menu_fnc_createAction;
 ["CAManBase",1,["ACE_SelfActions"],_release,true] call ace_interact_menu_fnc_addActionToClass;
};
private _near = nearestObjects [player,["CAManBase","WeaponHolder","GroundWeaponHolder","WeaponHolderSimulated","Bag_Base"],4];
{
 private _object = _x;
 private _entries = _object getVariable ["fieldlink_worldEntries",[]];
 if (_entries isNotEqualTo (_object getVariable ["fieldlink_handsetActionEntries",[]])) then {
  {_object removeAction _x;} forEach (_object getVariable ["fieldlink_handsetActionIds",[]]);
  private _ids = [];
  {
   _x params ["_key","_label","_band"];
   if (_object != player && {!(_object isKindOf "CAManBase") || {!alive _object} || {_band == 1}}) then {
    _ids pushBack (_object addAction ["Use "+_label+" handset",{params ["_target","_caller","_id","_key"];[_caller,"take",_key] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];},_key,1.5,true,true,"","alive _this && {(_this getVariable ['fieldlink_handset',[]]) isEqualTo []}",3]);
   };
  } forEach _entries;
  _object setVariable ["fieldlink_handsetActionEntries",_entries];_object setVariable ["fieldlink_handsetActionIds",_ids];
 };
} forEach _near;
if (!(player getVariable ["fieldlink_handsetReleaseAction",false])) then {
 player setVariable ["fieldlink_handsetReleaseAction",true];
 player addAction ["Hang up radio handset",{params ["_target","_caller"];[_caller,"release"] remoteExecCall [FIELDLINK_QFUNC(radios,handsetServer),2];},nil,1.5,true,true,"","(_this getVariable ['fieldlink_handset',[]]) isNotEqualTo []"];
};
