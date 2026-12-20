#include "\z\fieldlink\addons\main\script_function.hpp"
// Music-only response to the shared geometry probe. Cabin loss is applied separately by the mixer.
params ["_probe",["_previous",[]],["_elapsed",0.25],["_outdoor",false]];
private _target = +_probe;
// Outdoor partial cover should color the music gently, not become a full low-pass wall.
if (!_outdoor && {(_probe select 0) <= FIELDLINK_VOICE_OUTDOOR_OBSTRUCTION && {(_probe select 1) <= 1}}) then {
 _target = [(_probe select 0)*0.5,(_probe select 1)*0.4,1-(1-(_probe select 2))*0.3];
};
if (count _previous != 3) exitWith {_target};
// Time-based easing suppresses single-probe flips; sustained buildings/terrain retain full loss.
private _blend = 1-exp (-((_elapsed max 0) min 2)/([0.45,0.9] select _outdoor));
[0,1,2] apply {private _old = _previous select _x;_old+((_target select _x)-_old)*_blend}
