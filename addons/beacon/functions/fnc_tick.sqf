#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {
 {
  private _lock = _x getVariable ["fieldlink_beacon_lock",[]];
  if (count _lock == 4) then {
   _lock params ["_unit","_token","_time"];
   if (!alive _x || {isNull _unit} || {!isPlayer _unit} || {!([_unit] call fieldlink_fnc_beacon_available)} || {serverTime-_time > 5}) then {
    _x setVariable ["fieldlink_beacon_lock",[],true];
    if (!isNull _unit && {isPlayer _unit}) then {["cancel",_token] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];};
   };
  };
 } forEach fieldlink_beacon_locks;
 fieldlink_beacon_locks = fieldlink_beacon_locks select {!isNull _x && {(_x getVariable ["fieldlink_beacon_lock",[]]) isNotEqualTo []}};

 if (serverTime >= (missionNamespace getVariable ["fieldlink_beacon_supplyAt",-1])) then {
  fieldlink_beacon_supplyAt = serverTime+3;
  {[_x] call fieldlink_fnc_beacon_vehicle;} forEach vehicles;
  {[_x] call fieldlink_fnc_beacon_register;} forEach allMissionObjects "fieldlink_rescue_beacon";
 };
 fieldlink_beacon_registry = fieldlink_beacon_registry select {!isNull _x};
 {
  private _object = _x;
  private _busy = _object getVariable ["fieldlink_beacon_busy",[]];
  private _unavailable = !alive _object || {isObjectHidden _object} || {!isNull attachedTo _object} || {!isNull isVehicleCargo _object};
  if (_unavailable && {_object getVariable ["fieldlink_beacon_active",false]}) then {_object setVariable ["fieldlink_beacon_active",false,true];};
  if (_busy isNotEqualTo []) then {
   _busy params ["_action","_unit","_until"];
   if (_unavailable || {isNull _unit} || {!alive _unit} || {!isPlayer _unit} || {_unit distance _object > 3} || {!isNull objectParent _unit} || {_unit getVariable ["ACE_isUnconscious",false]}) then {
    _object setVariable ["fieldlink_beacon_busy",[],true];_object animateSource ["deploy",0];
    if (!isNull _unit) then {["notice","Beacon operation cancelled. Beacon remains packed on the ground."] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];};
   } else {
    if (serverTime >= _until) then {
     _object setVariable ["fieldlink_beacon_busy",[],true];
     if (_action == "activate") then {
      _object setVariable ["fieldlink_beacon_side",side group _unit,true];
      _object setVariable ["fieldlink_beacon_active",true,true];
      _object setVariable ["fieldlink_beacon_activation",(_object getVariable ["fieldlink_beacon_activation",0])+1,true];
      ["notice","Rescue beacon broadcasting."] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];
     } else {
      ["notice","Beacon packed. Use Move Rescue Beacon or Return to Vehicle."] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];
     };
    };
   };
  };
 } forEach (fieldlink_beacon_registry select {!(_x isKindOf "fieldlink_personal_beacon")});
};
if (!hasInterface || {isNull player}) exitWith {};
// Beacon interactions always use the scroll menu, including with ACE loaded.
call {
 {
  private _target = _x;
  if (!(_target getVariable ["fieldlink_beacon_actions",false])) then {
   _target setVariable ["fieldlink_beacon_actions",true];
   private _actions = if (_target isKindOf "fieldlink_rescue_beacon") then {[["activate","Set up rescue beacon"],["pack","Pack rescue beacon"],["move","Move Rescue Beacon"],["return","Return to Vehicle"]]} else {[["grab","Grab Rescue Beacon"]]};
   {
    _x params ["_verb","_label"];
    _target addAction [_label,{params ["_target","_caller","_id","_verb"];[_verb,_target] call fieldlink_fnc_beacon_request;},_verb,1.5,true,true,"",format ["cursorObject isEqualTo _target && {[_this,_target,'%1'] call fieldlink_fnc_beacon_condition}",_verb],7];
   } forEach _actions;
  };
 } forEach (nearestObjects [player,["LandVehicle","Air","Ship","fieldlink_rescue_beacon"],15]);
};
