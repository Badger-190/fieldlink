#include "\z\fieldlink\addons\main\script_function.hpp"
// Shared deterministic trajectory for server hit validation and client rendering.
params ["_p","_now"];
private _phase = (((_now-(_p select 0)) max 0) mod (_p select 1))/(_p select 1);
private _amplitude = _p select 6;
private _offset = _p select 7;
private _warped = _phase + (_amplitude/(2*pi))*(sin (360*_phase+_offset)-sin _offset);
// Positive phase velocity, smooth reversals, and no jumps at the cycle boundary.
(0.5-0.5*cos (360*_warped)) max 0 min 1
