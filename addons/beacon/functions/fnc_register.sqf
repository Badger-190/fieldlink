#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
if (!isServer || {isNull _object} || {_object in fieldlink_beacon_registry}) exitWith {};
fieldlink_beacon_registry pushBack _object;
_object setVariable ["fieldlink_beacon_id",fieldlink_beacon_nextId,true];
fieldlink_beacon_nextId = fieldlink_beacon_nextId+1;
[{format ["Fieldlink beacon registered: %1 id=%2",typeOf _object,_object getVariable ["fieldlink_beacon_id",0]]}] call FIELDLINK_FUNC(main,rptLog);
