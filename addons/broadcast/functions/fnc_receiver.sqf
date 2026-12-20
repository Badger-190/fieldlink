#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object","_builtIn","_active","_audible"];
private _freq = _object getVariable ["fieldlink_broadcast_tuned",0];
private _station = (fieldlink_broadcast_stations select {((_x getVariable ["fieldlink_broadcast_profile",["",0]]) select 1) == _freq && {((_x getVariable ["fieldlink_broadcast_profile",["",0]]) select 0) != ""}}) param [0,objNull];
private _quality = 0;
private _sid = if (isNull _station) then {0} else {_station getVariable ["fieldlink_broadcast_id",0]};
private _id = _object getVariable ["fieldlink_speaker_id",0];
if (_id == 0) exitWith {false};
private _pos=(getPosASL _object) vectorAdd [0,0,0.1];
private _outside=_object getVariable ["fieldlink_speaker_outside",false];
private _cabin=0;private _vehicle="-";
if (_builtIn) then {_vehicle=netId _object;_cabin=([objNull,_object] call FIELDLINK_FUNC(voice,vehicleProfile)) select 1;};
private _wearer=attachedTo _object;
if (_wearer isKindOf "CAManBase") then {private _profile=[_wearer] call FIELDLINK_FUNC(voice,vehicleProfile);if (!isNull (_profile select 0)) then {_vehicle=netId (_profile select 0);_cabin=_profile select 1;};};
private _volume=_object getVariable ["fieldlink_speaker_volume",0.5];
private _on=_object getVariable ["fieldlink_speaker_playing",false];
if (_builtIn && {_cabin in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR]}) then {_outside=true;};
private _policy=[!isNull _station,_on,(allPlayers select {!(_x isKindOf "HeadlessClient_F")}) apply {_x distance _object},_active,_volume,_builtIn,_outside,_object getVariable ["fieldlink_speaker_seatPaused",false]] call FIELDLINK_FUNC(speaker,playbackPolicy);
private _enabled=_policy select 0;
if (_enabled) then {_quality=[_station,_object] call FIELDLINK_FUNC(broadcast,quality);if (_quality<=0) then {_enabled=false;_policy set [1,"No reception / outage"];};};
FIELDLINK_EXTENSION callExtension format ["broadcast_tune %1 %2 %3",_id,_sid,_quality];
private _opening=if (_builtIn && {!_outside}) then {[_object] call FIELDLINK_FUNC(speaker,cabinOpening)} else {0};
FIELDLINK_EXTENSION callExtension format ["music_grant %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12",_id,["0","4294967295"] select _enabled,_pos select 0,_pos select 1,_pos select 2,_volume,_object getVariable ["fieldlink_speaker_eq",0],_vehicle,_cabin,parseNumber _builtIn,parseNumber _outside,_opening];
private _name=if (isNull _station) then {"No station"} else {(_station getVariable "fieldlink_broadcast_profile") select 0};
private _reason=format ["%1 | %2 MHz | %3%% reception | %4",_name,_freq,round (_quality*100),_policy select 1];
if ((_object getVariable ["fieldlink_speaker_reason",""]) != _reason) then {_object setVariable ["fieldlink_speaker_reason",_reason,true];};
if ((_object getVariable ["fieldlink_speaker_stream",false]) != _enabled) then {_object setVariable ["fieldlink_speaker_stream",_enabled,true];};
if (_enabled && {_id in _audible} && {_volume>0} && {serverTime>=fieldlink_speaker_aiAt} && {missionNamespace getVariable ["fieldlink_voice_aiHearing",true]}) then {
 private _audibleRange=_policy select 2;
 {if (!isPlayer _x && {alive _x}) then {
  private _path=[_pos,eyePos _x,_object,_x] call FIELDLINK_FUNC(voice,obstruction);
  private _cabinLoss=if (_builtIn && {!_outside} && {objectParent _x!=_object}) then {(_cabin min 3)*(1-_opening)} else {0};
  private _range=_audibleRange*((0.3^((_path select 0)+_cabinLoss)) max 0.08);
  if (_object distance _x<_range) then {[_x,_station,getPosATL _object] remoteExecCall [FIELDLINK_QFUNC(speaker,ai),owner _x];};
 };} forEach (_object nearEntities ["CAManBase",_audibleRange]);
};
_enabled
