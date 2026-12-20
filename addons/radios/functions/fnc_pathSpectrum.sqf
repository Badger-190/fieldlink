#include "\z\fieldlink\addons\main\script_function.hpp"
// Equivalent-distance calibration at 30 and 512 MHz, not a full link budget.
// Original implementation using the standard single knife-edge approximation.
params ["_terrain","_edge","_terrainStrength","_clutter","_environment","_frequencyStrength"];
private _mix = _frequencyStrength max 0 min 1;
private _baseline = _terrain + _clutter + _environment;
[30,512] apply {
    private _v = _edge * sqrt (_x / 100);
    private _diffraction = if (_terrain > 0) then {(6.9 + 20 * log (sqrt ((_v - 0.1)^2 + 1) + _v - 0.1)) * _terrainStrength * 20} else {0};
    private _coverFactor = (sqrt (_x / 100)) max 0.65 min 1.8;
    private _frequencyLoss = _diffraction + (_clutter + _environment) * _coverFactor;
    (_baseline * (1 - _mix) + _frequencyLoss * _mix) max 0 min 100000
}
