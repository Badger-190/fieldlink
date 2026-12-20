#include "\z\fieldlink\addons\main\script_function.hpp"
// International Morse SOS: three short, three long, three short, then word gap.
params [["_elapsed",0,[0]]];
private _phase = (0 max _elapsed) mod 6.8;
private _on = false;
{_x params ["_start","_end"];if (_phase >= _start && {_phase < _end}) exitWith {_on = true;};} forEach [[0,0.2],[0.4,0.6],[0.8,1],[1.6,2.2],[2.4,3],[3.2,3.8],[4.4,4.6],[4.8,5],[5.2,5.4]];
_on
