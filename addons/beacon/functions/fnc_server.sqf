#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_object",objNull,[objNull]],["_position",[],[[]]],["_heading",0,[0]],["_request",-1,[0]]];
if (!isServer || {!isRemoteExecuted} || {isNull _unit} || {remoteExecutedOwner != owner _unit} || {!isPlayer _unit} || {!alive _unit}) exitWith {};
private _reply = {params ["_message"];["notice",_message] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];};
if (_action == "scan") exitWith {
 if (([_unit,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) == "")) exitWith {};
 if (serverTime-(_unit getVariable ["fieldlink_beacon_scanAt",-2]) < 0.4) exitWith {};
 _unit setVariable ["fieldlink_beacon_scanAt",serverTime];
 private _side = side group _unit;
 private _records = [];
 private _heard = _unit getVariable ["fieldlink_beacon_heard",createHashMap];
 private _retain = createHashMap;
 private _alert = false;
 private _diagnostics = [];
 {
  private _ownerSide = _x getVariable ["fieldlink_beacon_side",sideUnknown];
  private _access = fieldlink_beacon_visibility == 2 || {_side isEqualTo _ownerSide} || {fieldlink_beacon_visibility == 1 && {_ownerSide != sideUnknown} && {_side getFriend _ownerSide >= 0.6} && {_ownerSide getFriend _side >= 0.6}};
  private _valid = alive _x && {_x getVariable ["fieldlink_beacon_active",false]} && {!([_x] call FIELDLINK_FUNC(main,empDisabled))} && {!isObjectHidden _x} && {isNull attachedTo _x || {_x isKindOf "fieldlink_personal_beacon"}} && {isNull isVehicleCargo _x} && {_access};
  if (_access && {_x getVariable ["fieldlink_beacon_active",false]} && {!([_x] call FIELDLINK_FUNC(main,empDisabled))}) then {
   _diagnostics pushBack [_x getVariable ["fieldlink_beacon_id",0],alive _x,isObjectHidden _x,isNull attachedTo _x,isNull isVehicleCargo _x,fieldlink_beacon_unlimited || {_unit distance2D _x <= fieldlink_beacon_range*1000}];
  };
  private _key = str (_x getVariable ["fieldlink_beacon_id",0]);
  private _generation = _x getVariable ["fieldlink_beacon_activation",0];
  // Retain the heard generation for 50 m past the detection boundary.
  if (_valid && {fieldlink_beacon_unlimited || {_unit distance2D _x <= fieldlink_beacon_range*1000+50}} && {(_heard getOrDefault [_key,-1]) == _generation}) then {_retain set [_key,_generation];};
  if (alive _x && {_x getVariable ["fieldlink_beacon_active",false]} && {!([_x] call FIELDLINK_FUNC(main,empDisabled))} && {!isObjectHidden _x} && {isNull attachedTo _x || {_x isKindOf "fieldlink_personal_beacon"}} && {isNull isVehicleCargo _x} && {_access} && {fieldlink_beacon_unlimited || {_unit distance2D _x <= fieldlink_beacon_range*1000}}) then {
   _records pushBack [_x,_x getVariable ["fieldlink_beacon_id",0]];
   if ((_heard getOrDefault [_key,-1]) != _generation) then {_alert = true;};
   _retain set [_key,_generation];
  };
 } forEach fieldlink_beacon_registry;
 _unit setVariable ["fieldlink_beacon_heard",_retain];
 if (_alert) then {["detected",true] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];};
 ["records",_records,_diagnostics] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];
};
if (!([_unit] call fieldlink_fnc_beacon_available)) exitWith {};
if (_action in ["heartbeat","cancel","place"]) exitWith {
 if (isNull _object) exitWith {};
 private _lock = _object getVariable ["fieldlink_beacon_lock",[]];
 if (count _lock != 4 || {(_lock select 0) isNotEqualTo _unit} || {(_lock select 1) != _request}) exitWith {};
 if (_action == "heartbeat") exitWith {_lock set [2,serverTime];_object setVariable ["fieldlink_beacon_lock",_lock];};
 if (_action == "cancel") exitWith {_object setVariable ["fieldlink_beacon_lock",[],true];};
 _object setVariable ["fieldlink_beacon_lock",[],true];
 if (!alive _object || {!finite _heading}) exitWith {};
 private _surface = [_unit,_position,_object] call fieldlink_fnc_radios_boosterSurface;
 if (_surface isEqualTo []) exitWith {["Placement blocked. Beacon remains at its original location or in the vehicle."] call _reply;};
 private _beacon = _object;
 if ((_lock select 3) == "grab") then {
  if (!(_object getVariable ["fieldlink_beacon_stored",false])) exitWith {_beacon = objNull;};
  private _class = [configOf _object,"fieldlink_beacon_class","fieldlink_rescue_beacon",_object getVariable ["fieldlink_beacon_storedClass",""]] call FIELDLINK_FUNC(main,equipmentClass);
  _beacon = createVehicle [_class,ASLToATL (_surface select 0),[],0,"CAN_COLLIDE"];
  if (!isNull _beacon) then {_object setVariable ["fieldlink_beacon_stored",false,true];if (!isNil "fieldlink_fnc_emp_convert") then {[_object,_class,_beacon,"*"] call fieldlink_fnc_emp_convert;};};
 };
 if (isNull _beacon) exitWith {};
 [_beacon,_surface select 0,_surface select 1,_heading] call fieldlink_fnc_radios_boosterSnap;
 [_beacon] call fieldlink_fnc_beacon_register;
 [["Packed beacon placed. Use Set up rescue beacon to broadcast.","Personal beacon placed. Use Activate personal rescue beacon to broadcast."] select (_beacon isKindOf "fieldlink_personal_beacon")] call _reply;
};
if (serverTime-(_unit getVariable ["fieldlink_beacon_actionAt",-2]) < 0.5) exitWith {};
_unit setVariable ["fieldlink_beacon_actionAt",serverTime];
if (!([_unit,_object,_action] call fieldlink_fnc_beacon_condition)) exitWith {};
if (_action in ["grab","move"]) exitWith {
 if ((fieldlink_beacon_locks findIf {private _lock = _x getVariable ["fieldlink_beacon_lock",[]];count _lock == 4 && {(_lock select 0) isEqualTo _unit}}) >= 0) exitWith {};
 fieldlink_beacon_token = fieldlink_beacon_token+1;
 _object setVariable ["fieldlink_beacon_lock",[_unit,fieldlink_beacon_token,serverTime,_action],true];
 fieldlink_beacon_locks pushBackUnique _object;
 ["begin",[_object,fieldlink_beacon_token,_action]] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];
};
if (_action == "return") exitWith {
 private _vehicles = (nearestObjects [_object,["LandVehicle","Air","Ship"],7]) select {alive _x && {abs speed _x <= 1} && {!isNil {_x getVariable "fieldlink_beacon_stored"}} && {!(_x getVariable ["fieldlink_beacon_stored",true])} && {(_x getVariable ["fieldlink_beacon_lock",[]]) isEqualTo []}};
 if (_vehicles isEqualTo []) exitWith {};
 (_vehicles select 0) setVariable ["fieldlink_beacon_storedClass",typeOf _object,true];
 (_vehicles select 0) setVariable ["fieldlink_beacon_stored",true,true];
 if (!isNil "fieldlink_fnc_emp_convert") then {[_object,"*",_vehicles select 0,typeOf _object] call fieldlink_fnc_emp_convert;};
 [{format ["Fieldlink rescue beacon stored: %1",typeOf _object]}] call FIELDLINK_FUNC(main,rptLog);
 deleteVehicle _object;
 ["Rescue beacon returned to nearby vehicle."] call _reply;
};
if (!(_action in ["activate","pack"])) exitWith {};
[_object] call fieldlink_fnc_beacon_register;
_object setVariable ["fieldlink_beacon_active",false,true];
_object setVariable ["fieldlink_beacon_busy",[_action,_unit,serverTime+([10,3] select (_action == "activate"))],true];
_object animateSource ["deploy",parseNumber (_action == "activate")];
[["Packing beacon: signal stopped. Remain nearby for 10 seconds.","Setting up beacon: remain nearby for 3 seconds."] select (_action == "activate")] call _reply;
