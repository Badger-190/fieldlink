#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_key","_record"];
private _uids = [_key]+((_record select 2 select 2) apply {_x select 0});
private _people = allPlayers select {getPlayerUID _x in _uids && {side group _x == (_record select 0)} && {alive _x}};
private _commander = _people select {getPlayerUID _x == _key};
private _candidate = objNull;
if (_commander isNotEqualTo []) then {_candidate = objectParent (_commander select 0);};
if (isNull _candidate || {!(_candidate isKindOf "LandVehicle")}) then {
 private _mounted = _people select {objectParent _x isKindOf "LandVehicle"};
 if (_mounted isNotEqualTo []) then {_candidate = objectParent (_mounted select 0);} else {_candidate = objNull;};
};
// Keep the crew vehicle visible while its crew dismounts. No on-foot crew dots.
if (!isNull _candidate && {alive _candidate}) then {_record set [5,_candidate];};
private _vehicle = _record param [5,objNull];
if (isNull _vehicle || {!alive _vehicle}) exitWith {if (_commander isEqualTo []) then {objNull} else {_commander select 0}};
// Never follow a captured enemy vehicle.
if ((crew _vehicle findIf {alive _x && {side group _x != (_record select 0)}}) >= 0) exitWith {objNull};
_vehicle
