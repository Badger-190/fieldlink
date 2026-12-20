#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_vehicle",["_range",FIELDLINK_INFANTRY_PHONE_REACH]];
if (isNull _unit || {isNull _vehicle} || {!alive _unit} || {!alive _vehicle} || {!isNull objectParent _unit} || {lifeState _unit == "INCAPACITATED"} || {_unit getVariable ["ACE_isUnconscious",false]}) exitWith {false};
if (!(_vehicle isKindOf "LandVehicle")) exitWith {false};
private _profile = [objNull,_vehicle] call FIELDLINK_FUNC(voice,vehicleProfile);
if ((_profile select 1) != FIELDLINK_CABIN_ARMOR) exitWith {false};
// Measure reach from the hull bounds, not a displaced custom interaction point.
private _box = boundingBoxReal _vehicle;
private _pos = _vehicle worldToModel (getPosATL _unit);
private _closest = [];
for "_i" from 0 to 2 do {_closest pushBack (((_pos select _i) max (_box select 0 select _i)) min (_box select 1 select _i));};
_pos distance _closest <= _range
