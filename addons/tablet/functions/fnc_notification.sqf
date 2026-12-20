#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_kind","message"],["_slot",0],["_choice",0]];
if (!hasInterface) exitWith {};
if (_kind == "stopPreview") exitWith {private _id = missionNamespace getVariable ["fieldlink_tablet_tonePreview",-1]; if (_id >= 0) then {stopSound _id;}; fieldlink_tablet_tonePreview = -1;};
if (_kind in ["mascal","mascalPreview","command","commandPreview"]) exitWith {
 private _settings = fieldlink_tablet_prefs param [[9,10] select (_kind in ["command","commandPreview"]),[0,5]];
 if (_kind in ["mascalPreview","commandPreview"]) then {["stopPreview"] call FIELDLINK_FUNC(tablet,notification);};
 if ((_settings select 1) > 0) then {
  private _id = playSoundUI [format ["z\fieldlink\addons\tablet\sounds\alert%1.ogg",(_settings select 0)+1],(_settings select 1)/5,1];
  if (_kind in ["mascalPreview","commandPreview"]) then {fieldlink_tablet_tonePreview = _id;};
 };
};
private _preview = _kind == "preview";
if (!_preview) then {_slot = parseNumber (_kind == "alert"); _choice = (fieldlink_tablet_prefs param [7,[0,0]]) select _slot;};
if (!(_slot in [0,1]) || {!(_choice in ([[0,1,2,3],[0,1,2,3,4,5,6,7,8,9]] select _slot))}) exitWith {};
if (_preview) then {["stopPreview"] call FIELDLINK_FUNC(tablet,notification);};
private _path = format ["z\fieldlink\addons\tablet\sounds\%1%2.ogg",["txt","alert"] select _slot,_choice+1];
private _volume = (fieldlink_tablet_prefs param [8,[5,5]]) select _slot;
if (_volume == 0) exitWith {};
private _sound = playSoundUI [_path,_volume/5,1];
if (_preview) then {fieldlink_tablet_tonePreview = _sound;};
