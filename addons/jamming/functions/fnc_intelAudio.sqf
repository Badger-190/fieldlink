#include "\z\fieldlink\addons\main\script_function.hpp"
// Local playback and authoring. Responses are admitted only by server-guarded response.sqf.
disableSerialization;
params ["_mode",["_data",[]]];
switch (_mode) do {
 case "play": {['intelPlay',objNull,[_data,0]] call fieldlink_fnc_jamming_request;};
 case "stop": {
  fieldlink_hacking_audioReceiving = [];
  private _sound = missionNamespace getVariable ["fieldlink_hacking_audioSound",-1];
  if (_sound >= 0) then {stopSound _sound;};
  fieldlink_hacking_audioSound = -1;
  FIELDLINK_EXTENSION callExtension "intel_audio stop";
 };
 case "response": {
  private _kind = _data select 0;
  switch (_kind) do {
   case "file": {
    ["stop"] call fieldlink_fnc_jamming_intelAudio;
    fieldlink_hacking_audioSound = playSoundUI [getMissionPath (_data select 1),1,1];
   };
   case "chunk": {
    _data params ["","_id","_index","_total","_chunk","_token"];
    if (_index == 0) then {["stop"] call fieldlink_fnc_jamming_intelAudio;fieldlink_hacking_audioReceiving = [_id,_token];};
    if ([_id,_token] isNotEqualTo (missionNamespace getVariable ["fieldlink_hacking_audioReceiving",[]])) exitWith {};
    private _result = FIELDLINK_EXTENSION callExtension format ["intel_audio load %1 %2",_index,_chunk];
    if (_result != "OK") exitWith {systemChat "Fieldlink: recording playback could not be loaded.";};
    if (_index+1 < _total) then {if ((_index+1) mod 4 == 0) then {['intelPlay',objNull,[_id,_index+1,_token]] call fieldlink_fnc_jamming_request;};} else {
     _result = FIELDLINK_EXTENSION callExtension "intel_audio play";
     if (_result != "OK") then {systemChat "Fieldlink: voice playback must be connected to hear recordings.";};
    };
   };
   case "upload": {
    private _d = findDisplay 15800;
    if (isNull _d || {!(_d getVariable ["uploading",false])} || {(_data select 2) isNotEqualTo (_d getVariable ["target",objNull])}) exitWith {};
    private _index = _data select 1;
    if (_index >= (_d getVariable ["chunks",0])) then {
     _d setVariable ["uploading",false];_d setVariable ["recorded",true];
     (_d displayCtrl 15805) ctrlSetText "Recording ready. Save Intel to attach it.";
     (_d displayCtrl 15810) ctrlEnable true;
    } else {
     for "_i" from _index to ((_index+3) min ((_d getVariable ["chunks",0])-1)) do {
      private _chunk = FIELDLINK_EXTENSION callExtension format ["intel_audio read %1",_i];
      ['intelUploadChunk',_d getVariable ['target',objNull],[_i,_chunk]] call fieldlink_fnc_jamming_request;
     };
    };
   };
  };
 };
 case "record": {
  private _d = findDisplay 15800;if (isNull _d) exitWith {};
  if (_d getVariable ["uploading",false]) exitWith {};
  if (_d getVariable ["recording",false]) exitWith {["finish"] call fieldlink_fnc_jamming_intelAudio;};
  private _result = FIELDLINK_EXTENSION callExtension "intel_audio begin";
  if (_result != "OK") exitWith {(_d displayCtrl 15805) ctrlSetText "Recording unavailable: connect Fieldlink voice and check your microphone.";};
  _d setVariable ["recording",true];_d setVariable ["recorded",false];
  (_d displayCtrl 15810) ctrlEnable false;
  (_d displayCtrl 15806) ctrlSetText "STOP RECORDING";
  [_d] spawn {
   disableSerialization;params ["_d"];private _end = diag_tickTime+30;
   while {!isNull _d && {_d getVariable ["recording",false]} && {diag_tickTime < _end}} do {
    (_d displayCtrl 15805) ctrlSetText format ["Recording microphone: %1 seconds remaining",ceil (_end-diag_tickTime)];sleep 0.2;
   };
   if (!isNull _d && {_d getVariable ["recording",false]}) then {["finish"] call fieldlink_fnc_jamming_intelAudio;};
  };
 };
 case "finish": {
  private _d = findDisplay 15800;if (isNull _d) exitWith {};
  _d setVariable ["recording",false];(_d displayCtrl 15806) ctrlSetText "RECORD TRANSMISSION";
  private _count = parseNumber (FIELDLINK_EXTENSION callExtension "intel_audio finish");
  if (_count < 1) exitWith {(_d displayCtrl 15805) ctrlSetText "No audio captured.";(_d displayCtrl 15810) ctrlEnable true;};
  _d setVariable ["chunks",_count];_d setVariable ["uploading",true];
  (_d displayCtrl 15805) ctrlSetText "Uploading recording...";
  ['intelUploadStart',_d getVariable ['target',objNull],[_count]] call fieldlink_fnc_jamming_request;
  [_d] spawn {
   disableSerialization;params ["_d"];sleep 60;
   if (!isNull _d && {_d getVariable ["uploading",false]}) then {
    _d setVariable ["uploading",false];(_d displayCtrl 15810) ctrlEnable true;
    (_d displayCtrl 15805) ctrlSetText "Upload timed out. Record again or choose a mission file.";
   };
  };
 };
 case "close": {FIELDLINK_EXTENSION callExtension "intel_audio finish";};
};
