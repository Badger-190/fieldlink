#include "\z\fieldlink\addons\main\script_function.hpp"
// Invoked only by the validated server request dispatcher.
params ["_unit","_action","_logic","_data"];
private _curator = getAssignedCuratorLogic _unit;
if (isNull _curator) exitWith {};
private _notice = {params ["_text"];["notice",_text] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
if (_action == "intelSave") exitWith {
 private _session = _unit getVariable ["fieldlink_hacking_intelSession",[]];
 if (count _session != 2 || {serverTime > (_session select 1)} || {_logic isNotEqualTo (_session select 0)}) exitWith {};
 if (count _data != 3 || {!(_data isEqualTypeAll "")}) exitWith {};
 private _choice = _data select 2;
 private _audio = [];
 private _valid = true;
 switch (_choice) do {
  case "": {};
  case "@recording": {
   private _upload = _unit getVariable ["fieldlink_hacking_audioUpload",[]];
   if (count _upload == 3 && {(_upload select 0) isEqualTo _logic} && {count (_upload select 2) == (_upload select 1)}) then {_audio = ["recording",+(_upload select 2)];} else {_valid = false;};
  };
  case "@keep": {
   private _old = (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]) getOrDefault [_logic getVariable ["fieldlink_hacking_intelId",""],[]];
   _audio = _old param [3,[]];
  };
  default {if ([_choice] call fieldlink_fnc_jamming_intelFileValid) then {_audio = ["file",_choice];} else {_valid = false;};};
 };
 if (!_valid) exitWith {["Audio is not ready or its mission-relative path is invalid."] call _notice;};
 if ([_logic,_data select 0,_data select 1,false,_audio] call fieldlink_fnc_jamming_intelRegister) then {["Communication Intel attached."] call _notice;} else {["This object already serves another hacking role or is not eligible."] call _notice;};
 _unit setVariable ["fieldlink_hacking_intelSession",[]];
 _unit setVariable ["fieldlink_hacking_audioUpload",[]];
};
if (isNull _logic || {(_data param [1,objNull]) isNotEqualTo _curator} || {!(typeOf _logic in ["fieldlink_towerToggleZeus","fieldlink_intelZeus"])} || {_logic getVariable ["fieldlink_hacking_used",false]}) exitWith {};
_logic setVariable ["fieldlink_hacking_used",true];
if (typeOf _logic == "fieldlink_towerToggleZeus") then {
 private _tower = [getPosATL _logic,100] call fieldlink_fnc_jamming_findTower;
 if (isNull _tower) then {["No registered relay tower within 100 meters."] call _notice;} else {
  private _disable = !(_tower getVariable ["fieldlink_hacking_disabled",false]);
  [_tower,_disable,true,0,objNull,"zeus"] call fieldlink_fnc_jamming_towerSet;
  [format ["%1: %2 (pending recovery cleared).",typeOf _tower,["enabled","disabled"] select _disable]] call _notice;
 };
} else {
 private _target = _data param [0,objNull,[objNull]];
 if (isNull _target || {!(_target in curatorEditableObjects _curator)} || {_target isKindOf "Man"} || {_target isKindOf "Logic"}) then {["Place Communication Intel on an editable object."] call _notice;} else {
  _unit setVariable ["fieldlink_hacking_intelSession",[_target,serverTime+300]];
  private _record = (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]) getOrDefault [_target getVariable ["fieldlink_hacking_intelId",""],["Communication Intel",""]];
  _unit setVariable ["fieldlink_hacking_audioUpload",[]];
  private _audio = _record param [3,[]];
  private _choice = if (_audio isEqualTo []) then {""} else {if ((_audio select 0) == "file") then {_audio select 1} else {"@keep"}};
  ["intelEditor",[_target,_record select 0,_record select 1,_choice,call fieldlink_fnc_jamming_intelFiles]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
 };
};
deleteVehicle _logic;
