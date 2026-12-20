#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_mode","tick"],["_value",""]];
if (!hasInterface) exitWith {};
if (_mode == "stopRing") exitWith {
 private _handle = _value select 0;
 if (_handle isEqualType objNull) then {deleteVehicle _handle;} else {if (_handle >= 0) then {stopSound _handle;};};
 deleteVehicle (_value param [2,objNull]);
};
if (_mode == "previewStop") exitWith {private _id = missionNamespace getVariable [FIELDLINK_QVAR(phone,previewSound),-1]; if (_id >= 0) then {stopSound _id;}; FIELDLINK_VAR(phone,previewSound) = -1;};
if (_mode == "preview") exitWith {
 ["previewStop"] call FIELDLINK_FUNC(phone,audio);
 private _prefs = FIELDLINK_VAR(phone,prefs);
 private _clip = [_value,_prefs select (parseNumber (_value == "vibrate"))] call FIELDLINK_FUNC(phone,audioCatalog);
 if (_clip isNotEqualTo []) then {FIELDLINK_VAR(phone,previewSound) = playSoundUI ["z\fieldlink\addons\phone\sounds\"+(_clip select 0)+".ogg",.7,1];};
};
if (_mode == "cancel") exitWith {
 FIELDLINK_VAR(phone,suppressedCall) = (FIELDLINK_VAR(phone,call) param [3,-1]);
 private _id = missionNamespace getVariable [FIELDLINK_QVAR(phone,progressSound),-1]; if (_id >= 0) then {stopSound _id;};
 FIELDLINK_VAR(phone,progressSound) = -1; FIELDLINK_VAR(phone,progressKey) = "";
 private _token = str FIELDLINK_VAR(phone,suppressedCall); private _ring = FIELDLINK_VAR(phone,ringSounds) getOrDefault [_token,[]]; if (_ring isNotEqualTo []) then {["stopRing",_ring] call FIELDLINK_FUNC(phone,audio); FIELDLINK_VAR(phone,ringSounds) deleteAt _token;};
};
private _call = FIELDLINK_VAR(phone,call);
private _fresh = diag_tickTime-(missionNamespace getVariable [FIELDLINK_QVAR(phone,lastServer),-100]) < 3;
private _key = ""; private _sound = ""; private _offset = 0;
if (_fresh && {alive player} && {([player,"Phone"] call FIELDLINK_FUNC(main,deviceItem) != "")} && {_call isNotEqualTo []} && {(_call select 3) != FIELDLINK_VAR(phone,suppressedCall)} && {(_call select 0) in ["dial","unreachable"]}) then {
 private _phase = [serverTime-(_call select 2)] call FIELDLINK_FUNC(phone,timeline);
 _sound = _phase select 1; _offset = _phase select 3;
 if (_sound != "") then {_key = str [_call select 3,_phase select 2,_sound];};
};
if (_key != FIELDLINK_VAR(phone,progressKey)) then {
 if (FIELDLINK_VAR(phone,progressSound) >= 0) then {stopSound FIELDLINK_VAR(phone,progressSound);};
 FIELDLINK_VAR(phone,progressKey) = _key; FIELDLINK_VAR(phone,progressSound) = -1;
 if (_sound != "") then {FIELDLINK_VAR(phone,progressSound) = playSoundUI ["z\fieldlink\addons\phone\sounds\"+_sound+".ogg",.8,1,false,_offset];};
};
private _heard = [];
if (diag_tickTime-FIELDLINK_VAR(phone,audibleAt) < 3) then {
 {
  _x params ["_source","_token","_start","_prefs"];
  private _volume = _prefs select 2;
  private _vibrate = _volume == 0;
  if (!isNull _source && {alive _source} && {_token != FIELDLINK_VAR(phone,suppressedCall)} && {_source != player || {_call isNotEqualTo [] && {(_call select 0) == "ring"} && {(_call select 3) == _token}}} && {if (_vibrate) then {_source == player} else {player distance _source < 10*_volume}}) then {
   private _clip = [["ring","vibrate"] select _vibrate,_prefs select ([0,1] select _vibrate)] call FIELDLINK_FUNC(phone,audioCatalog);
   _clip params ["_file","_duration"];
   private _elapsed = (serverTime-_start) max 0;
   private _cycle = floor (_elapsed/(_duration+.5)); private _at = _elapsed-_cycle*(_duration+.5);
   private _id = str _token;
   private _signature = str [_file,_volume,_cycle];
   if (_at < _duration) then {
    _heard pushBack _id;
    private _old = FIELDLINK_VAR(phone,ringSounds) getOrDefault [_id,[-1,"",objNull]];
    if ((_old select 1) != _signature) then {
     ["stopRing",_old] call FIELDLINK_FUNC(phone,audio);
     private _emitter = objNull;
     private _soundId = if (_vibrate) then {playSoundUI ["z\fieldlink\addons\phone\sounds\"+_file+".ogg",.5,1,false,_at]} else {
      _emitter = "#particlesource" createVehicleLocal (getPosATL _source);
      _emitter attachTo [_source,[0,0,1]];
      _emitter say3D [format ["fieldlink_phone_ring%1_volume%2",(_prefs select 0)+1,_volume],10*_volume,1,0,_at,false]
     };
     FIELDLINK_VAR(phone,ringSounds) set [_id,[_soundId,_signature,_emitter]];
    };
   };
  };
 } forEach FIELDLINK_VAR(phone,audibleRings);
};
{if (!(_x in _heard)) then {["stopRing",FIELDLINK_VAR(phone,ringSounds) get _x] call FIELDLINK_FUNC(phone,audio); FIELDLINK_VAR(phone,ringSounds) deleteAt _x;};} forEach keys FIELDLINK_VAR(phone,ringSounds);
