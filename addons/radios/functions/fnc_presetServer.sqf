#include "\z\fieldlink\addons\main\script_function.hpp"
// Entry only through authenticated radios/server dispatch. Curator-only authoring.
params ["_unit","_action","_id","_data"];
private _curator = getAssignedCuratorLogic _unit;
if (isNull _curator) exitWith {};
if (isNil "fieldlink_radios_presets") then {fieldlink_radios_presets = createHashMap;};
private _message = "";
if (_action == "presetEdit") then {
 private _logic = _data param [0,objNull,[objNull]];
 if (isNull _logic || {typeOf _logic != "fieldlink_radioPresetsZeus"} || {_logic getVariable ["used",false]} || {!(_logic in curatorEditableObjects _curator)}) exitWith {};
 _logic setVariable ["used",true];deleteVehicle _logic;
 _unit setVariable ["fieldlink_presetEditorUntil",serverTime+1800];
};
if (serverTime > (_unit getVariable ["fieldlink_presetEditorUntil",-1])) exitWith {};
if (_action in ["presetPut","presetDelete"]) then {
 private _revision = _data param [0,-1,[0]];
 if (_revision != (missionNamespace getVariable ["fieldlink_radios_presetRevision",0])) then {_message = "The net plan changed. Reloaded current entries; select the entry and try again.";} else {
  if (_action == "presetDelete") then {
   if (_id in fieldlink_radios_presets) then {fieldlink_radios_presets deleteAt _id;fieldlink_radios_presetRevision = _revision+1;_message = "Preset removed. Radios already tuned remain unchanged.";};
  } else {
   private _r = [_data param [1,[]]] call FIELDLINK_FUNC(radios,presetValidate);
   if (_r isEqualTo []) then {_message = "Check name (1-24 characters), frequency band and four-digit code.";} else {
    if (_id == "" && {count fieldlink_radios_presets >= 128}) then {_message = "Maximum 128 presets reached.";} else {
     if (_id == "" || {_id in fieldlink_radios_presets}) then {
      if (_id == "") then {fieldlink_radios_presetNext = (missionNamespace getVariable ["fieldlink_radios_presetNext",0])+1;_id = str fieldlink_radios_presetNext;};
      fieldlink_radios_presets set [_id,_r];fieldlink_radios_presetRevision = _revision+1;_message = "Radio preset saved.";
     };
    };
   };
  };
 };
};
private _rows = [];{_rows pushBack ([_x]+(fieldlink_radios_presets get _x));} forEach keys fieldlink_radios_presets;_rows = [_rows,[],{parseNumber (_x select 0)},"ASCEND"] call BIS_fnc_sortBy;
["editor",[missionNamespace getVariable ["fieldlink_radios_presetRevision",0],_rows,_message]] remoteExecCall [FIELDLINK_QFUNC(radios,presetResponse),owner _unit];
