#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_mode","tick",[""]],["_vehicle",objNull,[objNull]]];
if (!isServer) exitWith {};
private _release = {
 params ["_person","_old",["_rope",objNull],["_endpoint",objNull]];
 // Keep object handles in the server record so deletion of a player/vehicle
 // cannot orphan the rope or its hand endpoint.
 if (!isNull _rope) then {ropeDestroy _rope;};
 if (!isNull _endpoint) then {detach _endpoint;deleteVehicle _endpoint;};
 if (!isNull _old && {(_old getVariable ["fieldlink_infantryPhone_user",objNull]) isEqualTo _person}) then {_old setVariable ["fieldlink_infantryPhone_user",objNull,true];};
 if (!isNull _person) then {_person setVariable ["fieldlink_infantryPhone_vehicle",objNull,true];};
};
if (_mode == "tick") exitWith {
 if (isRemoteExecuted) exitWith {};
 private _keep = [];
 {
  _x params ["_person","_car",["_rope",objNull],["_endpoint",objNull],["_anchor",[0,0,0]]];
  if (!isNull _person && {isPlayer _person} && {!isNull _rope} && {!isNull _endpoint} && {[_person,_car,FIELDLINK_INFANTRY_PHONE_RANGE] call FIELDLINK_FUNC(voice,infantryPhoneEligible)}) then {
   private _needed = ((_car modelToWorldWorld _anchor) distance (getPosASL _endpoint))+0.7;
   if (abs ((ropeLength _rope)-_needed)>0.3) then {ropeUnwind [_rope,20,_needed max 0.7];};
   _keep pushBack _x;
  } else {
   _x call _release;
  };
 } forEach (missionNamespace getVariable ["fieldlink_infantryPhone_connections",[]]);
 missionNamespace setVariable ["fieldlink_infantryPhone_connections",_keep];
};
if (isNull _unit || {!isPlayer _unit}) exitWith {};
private _host = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
private _connections = missionNamespace getVariable ["fieldlink_infantryPhone_connections",[]];
if (_mode == "hangup") exitWith {
 {if ((_x select 0) == _unit) then {_x call _release;};} forEach _connections;
 missionNamespace setVariable ["fieldlink_infantryPhone_connections",_connections select {(_x select 0) != _unit}];
};
if (_mode != "pickup" || {!([_unit,_vehicle] call FIELDLINK_FUNC(voice,infantryPhoneEligible))}) exitWith {};
if (diag_tickTime-(_unit getVariable ["fieldlink_infantryPhone_request",-1]) < .25) exitWith {};
_unit setVariable ["fieldlink_infantryPhone_request",diag_tickTime];
private _holder = _vehicle getVariable ["fieldlink_infantryPhone_user",objNull];
if (!isNull _holder && {_holder != _unit} && {isPlayer _holder} && {[_holder,_vehicle,FIELDLINK_INFANTRY_PHONE_RANGE] call FIELDLINK_FUNC(voice,infantryPhoneEligible)}) exitWith {};
{if ((_x select 0) == _unit || {(_x select 1) == _vehicle}) then {_x call _release;};} forEach _connections;
_connections = _connections select {(_x select 0) != _unit && {(_x select 1) != _vehicle}};
// A tiny hidden vanilla PhysX object provides a rope-compatible hand endpoint.
// No force-bearing rope is attached directly to the soldier.
private _endpoint = createVehicle ["fieldlink_infantryPhoneEndpoint",getPosATL _unit,[],0,"CAN_COLLIDE"];
_endpoint hideObjectGlobal true;
_endpoint allowDamage false;
_endpoint enableRopeAttach true;
_endpoint attachTo [_unit,[0,0,0],"LeftHand",true];
// Bounding boxes include barrels, antennas and stowage. Find a real rear hull
// surface instead of treating the corner of that box as a phone mount.
private _bounds = boundingBoxReal _vehicle;
private _anchor = [];
{
 if (_anchor isEqualTo []) then {
  private _xPos = (_bounds select 1 select 0)*_x;
  private _zPos = (_bounds select 0 select 2)+1.2;
  private _from = _vehicle modelToWorldWorld [_xPos,(_bounds select 0 select 1)-1,_zPos];
  private _to = _vehicle modelToWorldWorld [_xPos,(_bounds select 1 select 1)+1,_zPos];
  private _hits = lineIntersectsSurfaces [_from,_to,_unit,_endpoint,true,-1,"GEOM","VIEW"];
  private _index = _hits findIf {(_x select 2) isEqualTo _vehicle || {(_x select 3) isEqualTo _vehicle}};
  if (_index >= 0) then {
   private _hit = _hits select _index;
   _anchor = _vehicle worldToModel (ASLToAGL ((_hit select 0) vectorAdd ((_hit select 1) vectorMultiply 0.03)));
  };
 };
} forEach [0.65,0.4,0];
if (_anchor isEqualTo []) exitWith {
 detach _endpoint;deleteVehicle _endpoint;
 missionNamespace setVariable ["fieldlink_infantryPhone_connections",_connections];
 [{"Fieldlink infantry phone: no hull surface found; connection cancelled."}] call FIELDLINK_FUNC(main,rptLog);
};
// Pay out only the needed cable, retaining light slack rather than a full coil.
private _length = (((_vehicle modelToWorldWorld _anchor) distance (getPosASL _endpoint))+0.7) max 0.7;
private _rope = ropeCreate [_vehicle,_anchor,_endpoint,[0,0,0],_length];
if (isNull _rope) exitWith {
 detach _endpoint;deleteVehicle _endpoint;
 missionNamespace setVariable ["fieldlink_infantryPhone_connections",_connections];
 [{"Fieldlink infantry phone: rope creation failed; connection cancelled."}] call FIELDLINK_FUNC(main,rptLog);
};
_connections pushBack [_unit,_vehicle,_rope,_endpoint,_anchor];
missionNamespace setVariable ["fieldlink_infantryPhone_connections",_connections];
_vehicle setVariable ["fieldlink_infantryPhone_user",_unit,true];
_unit setVariable ["fieldlink_infantryPhone_vehicle",_vehicle,true];
