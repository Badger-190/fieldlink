#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {false};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {true};
if (FIELDLINK_VAR(voice,debugActive)) exitWith {call FIELDLINK_FUNC(voice,debugToggle)};
if (diag_tickTime < FIELDLINK_VAR(voice,debugPending)) exitWith {true};
if (!FIELDLINK_VAR(voice,allowDebug)) exitWith {hintSilent "Fieldlink: enable Allow debug speaker tests in server Addon Options first."; true};
if (!FIELDLINK_VAR(voice,wasConnected)) exitWith {hintSilent "Fieldlink: connect to the voice server first."; true};
private _class = FIELDLINK_VAR(radios,selected);
if (_class == "" || {!(_class in ([player] call FIELDLINK_FUNC(radios,inventory)))}) exitWith {hintSilent "Fieldlink: select an owned handheld first."; true};
FIELDLINK_VAR(voice,debugPending) = diag_tickTime + 1;
private _request = [player,FIELDLINK_VAR(radios,debugSlot),_class];
if (isServer) then {_request call FIELDLINK_FUNC(radios,debugRequest);} else {_request remoteExecCall [FIELDLINK_QFUNC(radios,debugRequest),2];};
true
