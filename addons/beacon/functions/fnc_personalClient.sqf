#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {};
private _ace = isClass (configFile >> "CfgPatches" >> "ace_interact_menu");
if (_ace) then {call fieldlink_fnc_beacon_personalAce;};
if (!_ace) then {
private _classes = (items player) select {getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal") == 1};
_classes = _classes arrayIntersect _classes;
private _signature = [player,_classes];
if (_signature isNotEqualTo (missionNamespace getVariable ["fieldlink_personal_actionsSignature",[]])) then {
 {(_x select 0) removeAction (_x select 1);} forEach (missionNamespace getVariable ["fieldlink_personal_itemActions",[]]);
 private _actions = [];
 {
  private _class = _x;
  private _label = getText (configFile >> "CfgWeapons" >> _class >> "displayName");
  {
   _x params ["_verb","_prefix"];
   private _id = player addAction [_prefix+_label,{params ["_target","_caller","_id","_args"];_args params ["_verb","_class"];[_caller,_verb,objNull,_class] remoteExecCall ["fieldlink_fnc_beacon_personalServer",2];},[_verb,_class],1.5,false,true,"","alive _this && {isNull objectParent _this} && {!(_this getVariable ['ACE_isUnconscious',false])}"];
   _actions pushBack [player,_id];
  } forEach [["ground","Place on ground: "],["belt","Attach to belt: "]];
 } forEach _classes;
 fieldlink_personal_itemActions = _actions;fieldlink_personal_actionsSignature = _signature;
};
};
// Player-owned nearby actions avoid needing to aim at a 10 cm object in grass.
// Bind each action to an explicit beacon, never silently retarget at click time.
private _near = (nearestObjects [player,["fieldlink_personal_beacon"],FIELDLINK_PERSONAL_INTERACTION_RANGE]) select {
 alive _x && {!isObjectHidden _x} && {isNull attachedTo _x} && {(_x getVariable ["fieldlink_beacon_lock",[]]) isEqualTo []}
};
private _beacon = _near param [0,objNull];
private _oldNearby = missionNamespace getVariable ["fieldlink_personal_nearbyActions",[objNull,objNull,[]]];
// Deleted object references become objNull, so equality alone misses stale action IDs.
if ((_oldNearby select 0) isNotEqualTo player || {(_oldNearby select 1) isNotEqualTo _beacon} || {isNull _beacon && {(_oldNearby select 2) isNotEqualTo []}}) then {
 {(_oldNearby select 0) removeAction _x;} forEach (_oldNearby select 2);
 private _ids = [];
 if (!isNull _beacon) then {
  {
   _x params ["_verb","_label"];
   private _id = player addAction [format ["Beacon #%1: %2",_beacon getVariable ["fieldlink_beacon_id",0],_label],{
    params ["_target","_caller","_id","_args"];
    _args params ["_verb","_beacon"];
    [_caller,_verb,_beacon] remoteExecCall ["fieldlink_fnc_beacon_personalServer",2];
   },[_verb,_beacon],1.5,false,true,"",format ["alive _this && {!(_this getVariable ['ACE_isUnconscious',false])} && {private _beacon = (missionNamespace getVariable ['fieldlink_personal_nearbyActions',[objNull,objNull,[]]]) select 1; !isNull _beacon && {alive _beacon} && {!isObjectHidden _beacon} && {isNull attachedTo _beacon} && {_this distance _beacon <= %1} && {(_beacon getVariable ['fieldlink_beacon_lock',[]]) isEqualTo []}}",FIELDLINK_PERSONAL_INTERACTION_RANGE]];
   _ids pushBack _id;
  } forEach [["activate","Activate rescue signal"],["stop","Stop rescue signal"],["red","Toggle red SOS flash"],["pickup","Pack into inventory"],["attach","Attach to belt"],["move","Move on ground"]];
 };
 fieldlink_personal_nearbyActions = [player,_beacon,_ids];
};
// Inventory and belt self controls remain ACE-only when ACE is present.
if (_ace) exitWith {};
// Self actions keep belt controls accessible without looking directly at the belt model.
private _old = missionNamespace getVariable ["fieldlink_personal_beltActions",[objNull,[]]];
if ((_old select 0) isNotEqualTo player) then {{(_old select 0) removeAction _x;} forEach (_old select 1);_old = [player,[]];};
if ((_old select 1) isEqualTo []) then {
 {
  _x params ["_verb","_label"];
  private _id = player addAction [_label,{params ["_target","_caller","_id","_verb"];[_caller,_verb,_caller getVariable ["fieldlink_personal_belt",objNull]] remoteExecCall ["fieldlink_fnc_beacon_personalServer",2];},_verb,1.5,false,true,"","alive _this && {!isNull (_this getVariable ['fieldlink_personal_belt',objNull])}"];
  (_old select 1) pushBack _id;
 } forEach [["red","Belt beacon: toggle red SOS"],["stop","Belt beacon: stop transmission"],["activate","Belt beacon: activate"],["pickup","Belt beacon: pack into inventory"],["move","Belt beacon: place on ground"]];
};
fieldlink_personal_beltActions = _old;
