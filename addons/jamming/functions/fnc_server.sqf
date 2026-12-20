#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_object",objNull,[objNull]],["_data",[],[[]]],["_curatorRequest",false,[true]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit} || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
if (_action in ["intelPlay","intelUploadStart","intelUploadChunk"]) exitWith {[_unit,_action,_object,_data] call fieldlink_fnc_jamming_intelAudioServer;};
if (_action in ["moveHeartbeat","movePlace","moveCancel"]) exitWith {[_unit,_action,_object,_data] call fieldlink_fnc_jamming_moveServer;};
if (_action in ["objectiveZeus","intelSave"]) exitWith {[_unit,_action,_object,_data] call fieldlink_fnc_jamming_objectiveServer;};
if (_action == "zeusEnd") exitWith {
 if ((_unit getVariable ["fieldlink_jamming_curatorTarget",objNull]) isEqualTo _object) then {_unit setVariable ["fieldlink_jamming_curatorTarget",objNull];};
};
if (_action == "zeusCreate") exitWith {
 private _curator = getAssignedCuratorLogic _unit;
 if (isNull _curator || {isNull _object} || {typeOf _object != "fieldlink_jammerZeus"} || {(_data param [1,objNull]) isNotEqualTo _curator} || {_object getVariable ["fieldlink_jamming_used",false]}) exitWith {};
 _object setVariable ["fieldlink_jamming_used",true];
 private _target = _data param [0,objNull,[objNull]];
 if (!isNull _target && {!(_target in curatorEditableObjects _curator)}) exitWith {deleteVehicle _object;};
 if (isNull _target) then {
  _target = createVehicle ["fieldlink_jammer",getPosATL _object,[],0,"CAN_COLLIDE"];
  _curator addCuratorEditableObjects [[_target],true];
 };
 if ((_target getVariable ["fieldlink_jamming_move",[]]) isNotEqualTo []) exitWith {deleteVehicle _object;};
 if (!(_target isKindOf "fieldlink_jammer" || {_target isKindOf "LandVehicle"} || {_target isKindOf "Air"} || {_target isKindOf "Ship"})) exitWith {deleteVehicle _object;};
 _target setVariable ["fieldlink_jamming_vehicle",!(_target isKindOf "fieldlink_jammer"),true];
 _target setVariable ["fieldlink_jamming_side",-1,true];
 [_target] call fieldlink_fnc_jamming_register;
 private _s = +(_target getVariable "fieldlink_jamming_state");_s set [0,true];_target setVariable ["fieldlink_jamming_state",_s,true];
 [_target,1] call fieldlink_fnc_jamming_animate;
 _unit setVariable ["fieldlink_jamming_curatorTarget",_target];
 ["open",[_target,serverTime,+_s,true]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
 deleteVehicle _object;
};
if (!alive _unit || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {};
private _reply = {params ["_kind","_value"];[_kind,_value] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
if (_action in ["hackBegin","hackRotate","hackCancel"]) exitWith {[_unit,_action,_object,_data] call fieldlink_fnc_jamming_hackServer;};
if (_action == "scan") exitWith {
 if (([_unit,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) == "")) exitWith {};
 if (serverTime - (_unit getVariable ["fieldlink_jamming_lastScan",-20]) < 0.4) exitWith {};
 _unit setVariable ["fieldlink_jamming_lastScan",serverTime];
 private _best = 0;private _bearing = -1;private _near = false;
 {
  private _obj = _y; private _s = _obj getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1]];
  if (alive _obj && {!isObjectHidden _obj} && {isNull attachedTo _obj} && {isNull isVehicleCargo _obj} && {_s select 0} && {_s select 1} && {(_s select 6) >= 0}) then {
   private _warm = ((serverTime-(_s select 6))/30) max 0 min 1;
   private _d = _unit distance2D _obj;
   private _range = _s select 2;
   private _directional = _s param [7,false];
   private _angle = ((_obj getDir _unit)-(_s select 3)+540) mod 360 - 180;
   private _inside = _d <= _range*_warm;
   if (_directional) then {_inside = _d*cos _angle >= 0 && {_d*cos _angle <= _range*_warm} && {abs (_d*sin _angle) <= (_d*cos _angle)*1000/_range};};
   if (_inside) then {
    private _strength = (1-0.9*(_d/_range)) max 0.05;
    _strength = _strength * _warm;
    if (_strength > _best) then {_best = _strength;_bearing = _unit getDir _obj;_near = _d <= 50;};
   };
  };
 } forEach fieldlink_jamming_registry;
 ["scan",[_bearing,_best,serverTime,_near]] call _reply;
};
if (_action == "unload") exitWith {
 if (isNull _object || {_unit distance _object > 6} || {abs speed _object > 1}) exitWith {};
 private _crate = _object getVariable ["fieldlink_jamming_cargo",objNull];
 if (!([_unit,_crate] call fieldlink_fnc_jamming_access)) exitWith {["notice","Hack this jammer with the Signal Tool first."] call _reply;};
 if (isNull _crate || {!(_crate isKindOf "fieldlink_jammer")} || {attachedTo _crate isNotEqualTo _object}) exitWith {};
 private _rear = abs (((boundingBoxReal _object) select 0) select 1)+2;
 private _pos = _object modelToWorld [0,-_rear,0];_pos set [2,0];
 if (surfaceIsWater _pos || {lineIntersects [getPosASL _object vectorAdd [0,0,1],ATLToASL (_pos vectorAdd [0,0,1]),_object,_unit]}) exitWith {["notice","Move to clear, dry ground before unloading."] call _reply;};
 _object setVariable ["fieldlink_jamming_cargo",objNull,true];
 detach _crate;_crate setPosATL _pos;_crate hideObjectGlobal false;_crate enableSimulationGlobal true;
 _crate setVariable ["fieldlink_jamming_transport",objNull];_crate setVariable ["fieldlink_jamming_stored",false];
};
private _curatorAccess = _curatorRequest && {_action in ["start","stop"]} && {!isNull getAssignedCuratorLogic _unit} && {!isNull _object} && {(_unit getVariable ["fieldlink_jamming_curatorTarget",objNull]) isEqualTo _object};
if (isNull _object || {isNil {_object getVariable "fieldlink_jamming_id"}} || {!alive _object} || {isObjectHidden _object} || {!_curatorAccess && {!([_unit,_object] call fieldlink_fnc_jamming_near)}} || {!isNull attachedTo _object} || {!isNull isVehicleCargo _object}) exitWith {};
if ((fieldlink_jamming_registry getOrDefault [_object getVariable ["fieldlink_jamming_id",-1],objNull]) isNotEqualTo _object) exitWith {};
if (!_curatorAccess && {!([_unit,_object] call fieldlink_fnc_jamming_access)}) exitWith {["notice","Locked. Use the Signal Tool nearby to hack this jammer."] call _reply;};
if (serverTime-(_unit getVariable ["fieldlink_jamming_lastAction",-5]) < 0.25) exitWith {};
_unit setVariable ["fieldlink_jamming_lastAction",serverTime];
[_object] call fieldlink_fnc_jamming_register;
// Claim only after a valid operation reaches its mutation point. Server requests are serialized.
private _claim = {
 if ((_object getVariable ["fieldlink_jamming_side",-1]) == -2) then {
  _object setVariable ["fieldlink_jamming_side",[west,east,independent,civilian] find (side group _unit),true];
 };
};
if (_action == "moveBegin") exitWith {[_unit,_action,_object,_data] call fieldlink_fnc_jamming_moveServer;};
if (_action == "load") exitWith {
 if (!(_object isKindOf "fieldlink_jammer")) exitWith {};
 private _vehicle = _data param [0,objNull,[objNull]];
 private _state = _object getVariable ["fieldlink_jamming_state",[false,false]];
 if ((_state select 0) || {_state select 1}) exitWith {["notice","Close the jammer before loading it."] call _reply;};
 if (isNull _vehicle || {!alive _vehicle} || {_vehicle distance _object > 7} || {abs speed _vehicle > 1} || {!isNull (_vehicle getVariable ["fieldlink_jamming_cargo",objNull])} || {!((_vehicle isKindOf "Car") || {_vehicle isKindOf "Air"} || {_vehicle isKindOf "Ship"})}) exitWith {["notice","No stationary vehicle with an empty jammer cargo slot nearby."] call _reply;};
 call _claim;
 _vehicle setVariable ["fieldlink_jamming_cargo",_object,true];_object setVariable ["fieldlink_jamming_transport",_vehicle];_object setVariable ["fieldlink_jamming_stored",true];_object setVariable ["fieldlink_jamming_transportPos",getPosATL _vehicle];
 _object attachTo [_vehicle,[0,0,0]];_object hideObjectGlobal true;_object enableSimulationGlobal false;
};
private _s = +(_object getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false]]);
switch (_action) do {
 case "open": {
  call _claim;
  if (!(_s select 0)) then {_s set [0,true];[_object,1] call fieldlink_fnc_jamming_animate;_object setVariable ["fieldlink_jamming_openAt",serverTime+3];};
  ["open",[_object,(_object getVariable ["fieldlink_jamming_openAt",serverTime]) max serverTime,+_s]] call _reply;
 };
 case "close": {call _claim;_s set [0,false];_s set [1,false];_s set [6,-1];[_object,0] call fieldlink_fnc_jamming_animate;};
 case "stop": {call _claim;_s set [1,false];_s set [6,-1];if (_s select 0) then {[_object,1] call fieldlink_fnc_jamming_animate;};};
 case "start": {
  if (!(_s select 0) || {count _data != 5} || {serverTime < (_object getVariable ["fieldlink_jamming_openAt",0])}) exitWith {};
  _data params ["_directional","_range","_bearing","_low","_high"];
  if (!(_directional isEqualType true) || {(_data select [1,4]) findIf {!(_x isEqualType 0) || {!finite _x}} >= 0}) exitWith {};
  if (_range < 500 || {_range > ([10000,20000] select _directional)} || {_bearing < 0 || {_bearing >= 360}} || {_low < 300 || {_high > 5120} || {_low > _high}} || {_low != floor _low || {_high != floor _high}}) exitWith {};
  if (_s select 1) exitWith {["notice","Stop jamming before changing settings."] call _reply;};
  call _claim;
  _s = [true,true,_range,_bearing,_low,_high,serverTime,_directional];
  [_object,3] call fieldlink_fnc_jamming_animate;
 };
};
_object setVariable ["fieldlink_jamming_state",_s,true];
