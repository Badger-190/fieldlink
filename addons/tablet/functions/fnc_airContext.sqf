#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit",["_role",""]];
private _uid = getPlayerUID _unit; private _side = side group _unit;
if (_role == "") then {_role = (fieldlink_tablet_sessions getOrDefault [_uid,[]]) param [2,""];};
private _flightKey = ""; private _flight = []; private _squadronKey = ""; private _squadron = [];
{
 if ((_y select 0) == _side && {(_x == _uid && {_role == "Flight Commander"}) || {_role == "Pilot" && {((_y select 1 select 1) findIf {(_x select 0) == _uid}) >= 0}}}) exitWith {_flightKey = _x; _flight = _y;};
} forEach fieldlink_tablet_flights;
{
 if ((_y select 0) == _side && {(_x == _uid && {_role == "Squadron Commander"}) || {_flightKey != "" && {((_y select 1 select 1) findIf {(_x select 0) == _flightKey}) >= 0}}}) exitWith {_squadronKey = _x; _squadron = _y;};
} forEach fieldlink_tablet_squadrons;
[_flightKey,_flight,_squadronKey,_squadron]
