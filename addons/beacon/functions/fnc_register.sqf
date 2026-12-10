#include "..\script_component.hpp"
params ["_object"];
if (!isServer || {isNull _object} || {_object in fieldlink_beacon_registry}) exitWith {};
fieldlink_beacon_registry pushBack _object;
_object setVariable ["fieldlink_beacon_id",fieldlink_beacon_nextId,true];
fieldlink_beacon_nextId = fieldlink_beacon_nextId+1;
