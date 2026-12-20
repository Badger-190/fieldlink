#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {false};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {true};
if (diag_tickTime < FIELDLINK_VAR(voice,debugPending)) exitWith {true};
private _start = !FIELDLINK_VAR(voice,debugActive);
if (_start && {!FIELDLINK_VAR(voice,allowDebug)}) exitWith {hintSilent "Fieldlink: enable Allow debug speaker tests in the host/server Addon Options first."; true};
if (_start && {!FIELDLINK_VAR(voice,wasConnected)}) exitWith {hintSilent "Fieldlink: connect to the voice server before starting a debug test."; true};
FIELDLINK_VAR(voice,debugPending) = diag_tickTime + 1;
if (isServer) then {
    [player, _start] call FIELDLINK_FUNC(voice,debugRequest);
} else {
    [player, _start] remoteExecCall [FIELDLINK_QFUNC(voice,debugRequest), 2];
};
true
