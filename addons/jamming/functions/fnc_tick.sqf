#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {
 FIELDLINK_EXTENSION callExtension format ["jamming_policy %1 %2",missionNamespace getVariable ["fieldlink_jamming_mode",1],missionNamespace getVariable ["fieldlink_jamming_strength",1]];
 call fieldlink_fnc_jamming_moveTick;
 call fieldlink_fnc_jamming_hackTick;
 call fieldlink_fnc_jamming_objectiveTick;
 {
  [_x] call fieldlink_fnc_jamming_register;
 } forEach (allMissionObjects "fieldlink_jammer");
 private _remove = [];
 {
  private _obj = _y;
  private _transport = _obj getVariable ["fieldlink_jamming_transport",objNull];
  if (!isNull _transport && {alive _transport}) then {_obj setVariable ["fieldlink_jamming_transportPos",_transport modelToWorld [0,-5,0]];};
  if (_obj getVariable ["fieldlink_jamming_stored",false] && {isNull _transport || {!alive _transport}}) then {
   detach _obj;_obj setPosATL (_obj getVariable ["fieldlink_jamming_transportPos",getPosATL _obj]);_obj hideObjectGlobal false;_obj enableSimulationGlobal true;
   _transport setVariable ["fieldlink_jamming_cargo",objNull,true];_obj setVariable ["fieldlink_jamming_transport",objNull];_obj setVariable ["fieldlink_jamming_stored",false];
  };
  private _s = +(_obj getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false]]);
  private _running = alive _obj && {!isObjectHidden _obj} && {_s select 0} && {_s select 1} && {isNull attachedTo _obj} && {isNull isVehicleCargo _obj};
  if (!_running && {_s select 1}) then {_s set [1,false];_s set [6,-1];_obj setVariable ["fieldlink_jamming_state",_s,true];};
  private _warm = if (_running) then {((serverTime-(_s select 6))/30) max 0 min 1} else {0};
  if ([_obj] call FIELDLINK_FUNC(main,empDisabled)) then {_warm = 0;};
  private _pos = _obj modelToWorldWorld [0,0,(((boundingBoxReal _obj) select 1) select 2)+1];
  FIELDLINK_EXTENSION callExtension format ["jammer %1 %2 %3 %4 %5 %6 %7 %8 %9 %10",_x,_pos select 0,_pos select 1,_pos select 2,_s select 2,_s select 3,_s select 4,_s select 5,parseNumber (_s select 7),_warm];
  if (isNull _obj) then {_remove pushBack _x;};
 } forEach fieldlink_jamming_registry;
 {fieldlink_jamming_registry deleteAt _x;} forEach _remove;
};
if (!hasInterface || {isNull player}) exitWith {};
call fieldlink_fnc_jamming_zeusWatch;

{
 if (!(_x getVariable ["fieldlink_jamming_actions",false])) then {
  _x setVariable ["fieldlink_jamming_actions",true];
  _x addAction ["Move jammer",{["moveBegin",_this select 0] call fieldlink_fnc_jamming_request;},nil,1.3,true,true,"","alive _target && {_target isKindOf 'fieldlink_jammer'} && {isNull objectParent _this} && {!isObjectHidden _target} && {[_this,_target] call fieldlink_fnc_jamming_access}",4];
  _x addAction ["Open jammer",{["open",_this select 0] call fieldlink_fnc_jamming_request;},nil,1.5,true,true,"","alive _target && {[_this,_target] call fieldlink_fnc_jamming_near}",4];
  _x addAction ["Load jammer into nearby vehicle",{
   private _crate = _this select 0;
   private _vehicles = (nearestObjects [_crate,["Car","Air","Ship"],7]) select {alive _x && {abs speed _x <= 1} && {isNull (_x getVariable ["fieldlink_jamming_cargo",objNull])}};
   if (_vehicles isEqualTo []) then {systemChat "Fieldlink: no suitable vehicle nearby.";} else {["load",_crate,[_vehicles select 0]] call fieldlink_fnc_jamming_request;};
  },nil,1,false,true,"","alive _target && {_target isKindOf 'fieldlink_jammer'} && {[_this,_target] call fieldlink_fnc_jamming_access} && {!((_target getVariable ['fieldlink_jamming_state',[false]]) select 0)}",4];
  _x addAction ["Close jammer (stop jamming)",{["close",_this select 0] call fieldlink_fnc_jamming_request;},nil,1.4,true,true,"","alive _target && {[_this,_target] call fieldlink_fnc_jamming_access} && {(_target getVariable ['fieldlink_jamming_state',[false]]) select 0}",4];
 };
} forEach ((player nearObjects 30) select {!isNil {_x getVariable "fieldlink_jamming_id"}});
{
 if (!(_x getVariable ["fieldlink_jamming_cargoAction",false])) then {
  _x setVariable ["fieldlink_jamming_cargoAction",true];
  _x addAction ["Unload jammer",{["unload",_this select 0] call fieldlink_fnc_jamming_request;},nil,1.5,true,true,"","!isNull (_target getVariable ['fieldlink_jamming_cargo',objNull])",6];
 };
} forEach (nearestObjects [player,["Car","Air","Ship"],12]);
if (fieldlink_jamming_visible) then {
 private _nearby = [player] call fieldlink_fnc_jamming_hackTargets;
 fieldlink_hacking_nearby = _nearby;
 fieldlink_jamming_hackCandidate = _nearby param [0,objNull];
 if (!(missionNamespace getVariable ["fieldlink_uiItemSignalTool",""] in (items player + assignedItems player)) || {!alive player} || {!(( [player,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) then {["close"] call fieldlink_fnc_jamming_detector;} else {
  {if (!isNull _x) then {[_x] call fieldlink_fnc_jamming_detectDraw;};} forEach [findDisplay 15550,uiNamespace getVariable ["fieldlink_jamming_hud",displayNull]];
  if (serverTime >= fieldlink_jamming_nextScan) then {fieldlink_jamming_nextScan = serverTime+0.5;["scan"] call fieldlink_fnc_jamming_request;};
 };
};
private _d = findDisplay 15500;
if (!isNull _d) then {
 private _obj = uiNamespace getVariable ["fieldlink_jamming_object",objNull];
 private _s = _obj getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false]];
 private _zeus = _d getVariable ["curatorPanel",false] && {!isNull findDisplay 312} && {!isNull getAssignedCuratorLogic player};
 if (!alive _obj || {!_zeus && {!([player,_obj] call fieldlink_fnc_jamming_access)}} || {!(_s select 0)} || {!(( [player,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) then {_d closeDisplay 2;} else {
  private _warm = ((serverTime-(_s select 6))/30) max 0 min 1;
  (_d displayCtrl 15501) ctrlSetText (if (_s select 1) then {format ["%1 | %2%%",["WARMING UP","JAMMING"] select (_warm >= 1),round (_warm*100)]} else {"STANDBY"});
  if (_s select 1) then {[_d,_s] call fieldlink_fnc_jamming_syncDisplay;};
  private _editable = !(_s select 1);
  {(_d displayCtrl _x) ctrlEnable _editable;} forEach [15503,15504,15505,15506,15507,15508,15510,15513,15516];
  for "_id" from 15520 to 15527 do {(_d displayCtrl _id) ctrlEnable (_editable && {_d getVariable ["directional",false]});};
  (_d displayCtrl 15514) ctrlEnable (!_editable);
  (_d displayCtrl 15502) progressSetPosition ([_warm,0] select !(_s select 1));
 };
};
