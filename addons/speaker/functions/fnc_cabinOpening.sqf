#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_vehicle"];
if (isNull _vehicle) exitWith {0};
private _override = _vehicle getVariable ["fieldlink_speaker_cabinOpening",-1];
if (_override isEqualType 0 && {finite _override} && {_override >= 0}) exitWith {_override min 1};
private _mapping = _vehicle getVariable ["fieldlink_speaker_openingMapping",[]];
if (_mapping isEqualTo []) then {
 private _cfg = configOf _vehicle;
 private _weight = {
  params ["_name"];private _n = toLower _name;
  if ((["handle","wiper","engine","gear","weapon","bay","destruct","damage"] findIf {_n find _x >= 0}) >= 0) exitWith {0};
  if (_n find "door" >= 0) exitWith {1};
  if (_n find "hatch" >= 0) exitWith {0.8};
  if (_n find "window" >= 0) exitWith {0.65};0
 };
 private _animations = getArray (_cfg >> "fieldlink_speaker_cabinAnimations");
 if !(isArray (_cfg >> "fieldlink_speaker_cabinAnimations")) then {
  {_x params ["_name"];private _w = [_name] call _weight;if (_w > 0) then {_animations pushBack [_name,0,1,_w];};} forEach ((animationNames _vehicle) apply {[_x]});
 };
 private _sources = getArray (_cfg >> "fieldlink_speaker_cabinSources");
 if !(isArray (_cfg >> "fieldlink_speaker_cabinSources")) then {
  {private _name = configName _x;private _w = [_name] call _weight;if (_w > 0) then {_sources pushBack [_name,0,1,_w];};} forEach ("true" configClasses (_cfg >> "AnimationSources"));
 };
 _mapping = [_animations,_sources];_vehicle setVariable ["fieldlink_speaker_openingMapping",_mapping];
};
private _samples = [];
{_x params ["_name","_closed","_open","_weight"];_samples pushBack [_vehicle animationPhase _name,_closed,_open,_weight];} forEach (_mapping select 0);
{_x params ["_name","_closed","_open","_weight"];_samples pushBack [_vehicle animationSourcePhase _name,_closed,_open,_weight];} forEach (_mapping select 1);
private _damage = [];
private _hits = getAllHitPointsDamage _vehicle;
if (count _hits == 3) then {
 {private _n = toLower _x;private _weight = if (_n find "door" >= 0) then {1} else {[0,0.65] select (_n find "glass" >= 0 || {_n find "window" >= 0})};
  if (_weight > 0) then {_damage pushBack [(_hits select 2) select _forEachIndex,_weight];};
 } forEach (_hits select 0);
};
private _opening = [_samples,_damage] call FIELDLINK_FUNC(speaker,openingLevel);
// Turned-out crew expose an occupied hatch even when a mod has no named hatch animation.
if ((crew _vehicle findIf {isTurnedOut _x}) >= 0) then {_opening = _opening max 0.8;};
_opening
