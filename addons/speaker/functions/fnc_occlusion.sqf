#include "..\script_component.hpp"
FIELDLINK_EXTENSION callExtension format ["music volume 0 %1",if (missionNamespace getVariable ["fieldlink_speaker_listen",true]) then {missionNamespace getVariable ["fieldlink_speaker_master",1]} else {0}];
// Reapply local preferences before the first received frame after reconnect.
{
 private _id = _x getVariable ["fieldlink_speaker_id",0];
 if (_id > 0 && {!(isNil {_x getVariable "fieldlink_speaker_personalVolume"}) || {!(isNil {_x getVariable "fieldlink_speaker_personalMute"})}}) then {
  private _gain = if (_x getVariable ["fieldlink_speaker_personalMute",false]) then {0} else {_x getVariable ["fieldlink_speaker_personalVolume",1]};
  FIELDLINK_EXTENSION callExtension format ["music volume %1 %2",_id,_gain];
 };
} forEach fieldlink_speaker_objects;
private _raw = FIELDLINK_EXTENSION callExtension "music_sources";
if ((_raw select [0,1]) != "[") exitWith {};
{
 _x params ["_id","_xPos","_yPos","_zPos","_debug","_emitter"];
 private _index = fieldlink_speaker_objects findIf {str (_x getVariable ["fieldlink_speaker_id",0]) == _emitter};
 private _source = if (_index < 0) then {objNull} else {fieldlink_speaker_objects select _index};
 private _personal = if (_source getVariable ["fieldlink_speaker_personalMute",false]) then {0} else {_source getVariable ["fieldlink_speaker_personalVolume",1]};
 FIELDLINK_EXTENSION callExtension format ["music volume %1 %2",_emitter,_personal];
 private _path = [[_xPos,_yPos,_zPos],eyePos player,_source,player] call FIELDLINK_FUNC(voice,obstruction);
 FIELDLINK_EXTENSION callExtension format ["music_occlusion %1 %2 %3 %4",_id,_path select 0,_path select 1,_path select 2];
} forEach (parseSimpleArray _raw);
