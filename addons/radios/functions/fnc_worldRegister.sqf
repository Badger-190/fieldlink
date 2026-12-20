#include "\z\fieldlink\addons\main\script_function.hpp"
// Object init path for Eden/Zeus stations; startup catch-up and creation events cover existing/spawned objects.
params [["_object",objNull,[objNull]]];
if (!isServer || {is3DEN} || {isNull _object} || {!(_object isKindOf "fieldlink_radio_station")}) exitWith {false};
private _stations = missionNamespace getVariable ["fieldlink_radios_worldStations",[]];
_stations pushBackUnique _object;
missionNamespace setVariable ["fieldlink_radios_worldStations",_stations];
[{format ["Fieldlink station initialized: class=%1 net=%2 radio=%3 damage=%4",typeOf _object,netId _object,getText (configOf _object >> "fieldlink_radioClass"),damage _object]}] call FIELDLINK_FUNC(main,rptLog);
true
