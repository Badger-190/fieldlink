#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
{[_x] call fieldlink_fnc_beacon_personalBind;} forEach allUnits;
{
 private _beacon = _x;
 if (_beacon isKindOf "fieldlink_personal_beacon") then {
  private _activator = _beacon getVariable ["fieldlink_personal_activator",objNull];
  if (isNull _activator || {!alive _activator} || {!isPlayer _activator} || {!alive _beacon} || {isObjectHidden _beacon} || {!isNull isVehicleCargo _beacon}) then {
   if (_beacon getVariable ["fieldlink_beacon_active",false]) then {_beacon setVariable ["fieldlink_beacon_active",false,true];};
  };
  private _wearer = attachedTo _beacon;
  if (!isNull _wearer && {!alive _wearer || {!isPlayer _wearer}}) then {
   private _pos = getPosATL _beacon;
   detach _beacon;_pos set [2,0];_beacon setPosATL _pos;
   _wearer setVariable ["fieldlink_personal_belt",objNull,true];
  };
 };
} forEach fieldlink_beacon_registry;
