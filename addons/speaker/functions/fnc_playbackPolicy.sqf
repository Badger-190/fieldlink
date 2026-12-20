#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure policy: distances must come from human players, never nearby AI entities.
params ["_sourcePresent","_manualPlay","_humanDistances","_activeStreams","_volume",["_builtIn",false],["_outside",true],["_seatPaused",false]];
private _range = ([100,([50,200] select _outside)] select _builtIn)*((_volume max 0) min 1);
if (!_sourcePresent) exitWith {[false,"Off",_range]};
if (!_manualPlay) exitWith {[false,"Paused",_range]};
if (_seatPaused) exitWith {[false,"Paused while riding",_range]};
if ((_humanDistances findIf {_x <= ([150,250] select _builtIn)}) < 0) exitWith {[false,"Auto-paused: no players nearby",_range]};
if (_activeStreams >= 8) exitWith {[false,"Waiting for a music stream",_range]};
[true,"Playing",_range]
