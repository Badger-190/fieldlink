#include "\z\fieldlink\addons\main\script_function.hpp"
// Runs before grants, so only one emitter owns a carried track at any moment.
params ["_objects"];
{
 private _belt = _x;
 private _wearer = attachedTo _belt;
 private _lastVehicle=_belt getVariable ["fieldlink_speaker_lastVehicle",objNull];
 private _lastDriver=_belt getVariable ["fieldlink_speaker_lastDriver",false];
 private _old = _belt getVariable ["fieldlink_speaker_handoffVehicle",objNull];
 private _vehicle = if (_wearer isKindOf "CAManBase") then {objectParent _wearer} else {objNull};
 if (!isNull _old && {(_old getVariable ["fieldlink_speaker_source",objNull]) != _wearer}) then {
  if (alive _wearer && {_wearer in allPlayers}) then {
   _belt setVariable ["fieldlink_speaker_source",_wearer,true];_belt setVariable ["fieldlink_speaker_playing",_belt getVariable ["fieldlink_speaker_resumePlaying",false] && {!isNull (_old getVariable ["fieldlink_speaker_source",objNull])},true];
   _belt setVariable ["fieldlink_speaker_seek",_belt getVariable ["fieldlink_speaker_elapsed",0],true];_belt setVariable ["fieldlink_speaker_seekSerial",(_belt getVariable ["fieldlink_speaker_seekSerial",0])+1,true];
  };
  _old setVariable ["fieldlink_speaker_beltOrigin",objNull,true];_belt setVariable ["fieldlink_speaker_handoffVehicle",objNull,true];_old=objNull;
 };
 if (!isNull _old && {isNull _vehicle || {_vehicle != _old} || {driver _old != _wearer}}) then {
  if ((_old getVariable ["fieldlink_speaker_beltOrigin",objNull]) == _belt) then {
   if ((_old getVariable ["fieldlink_speaker_source",objNull]) == _wearer) then {[_old,_belt] call FIELDLINK_FUNC(speaker,transfer);};
   _old setVariable ["fieldlink_speaker_beltOrigin",objNull,true];
  };
  _belt setVariable ["fieldlink_speaker_handoffVehicle",objNull,true];
 };
 if (!isNull _vehicle && {_vehicle != _lastVehicle || {!_lastDriver}} && {driver _vehicle == _wearer} && {isNull (_belt getVariable ["fieldlink_speaker_handoffVehicle",objNull])} && {(_belt getVariable ["fieldlink_speaker_source",objNull]) == _wearer} && {_belt getVariable ["fieldlink_speaker_playing",false]} && {isNull (_vehicle getVariable ["fieldlink_speaker_source",objNull])}) then {
  if ([_belt,_vehicle] call FIELDLINK_FUNC(speaker,transfer)) then {_belt setVariable ["fieldlink_speaker_handoffVehicle",_vehicle,true];_vehicle setVariable ["fieldlink_speaker_beltOrigin",_belt,true];};
 };
 _belt setVariable ["fieldlink_speaker_lastVehicle",_vehicle];_belt setVariable ["fieldlink_speaker_lastDriver",!isNull _vehicle && {driver _vehicle == _wearer}];
 private _blocked = !isNull _vehicle;
 if ((_belt getVariable ["fieldlink_speaker_seatPaused",false]) isNotEqualTo _blocked) then {_belt setVariable ["fieldlink_speaker_seatPaused",_blocked,true];};
} forEach (_objects select {_x isKindOf "fieldlink_speaker_charge6"});
