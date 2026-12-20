#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only, mission roster identities remain stable through disconnect/respawn.
params ["_unit",["_role",""]];
private _uid = getPlayerUID _unit; private _side = side group _unit;
if (_role == "") then {_role = (fieldlink_tablet_sessions getOrDefault [_uid,[]]) param [2,""];};
private _crewKey = ""; private _crew = []; private _platoonKey = ""; private _platoon = [];
{
 if ((_y select 0) == _side && {(_x == _uid && {_role == "Vehicle Commander"}) || {_role == "Crewman" && {((_y select 2 select 2) findIf {(_x select 0) == _uid}) >= 0}}}) exitWith {_crewKey = _x; _crew = _y;};
} forEach (missionNamespace getVariable ["fieldlink_tablet_armorCrews",createHashMap]);
{
 if ((_y select 0) == _side && {(_x == _uid && {_role == "Platoon Leader"}) || {_crewKey != "" && {((_y select 1 select 2) findIf {(_x select 0) == _crewKey}) >= 0} && {(_crew select 2 select 1) == (_y select 1 select 1)}}}) exitWith {_platoonKey = _x; _platoon = _y;};
} forEach (missionNamespace getVariable ["fieldlink_tablet_armorPlatoons",createHashMap]);
[_crewKey,_crew,_platoonKey,_platoon]
