#include "\z\fieldlink\addons\main\script_function.hpp"
// Cargo and passenger firing positions are not vehicle radio crew stations.
params ["_unit"];
private _vehicle = objectParent _unit;
if (isNull _vehicle || {!alive _vehicle}) exitWith {[]};
private _seats = (fullCrew _vehicle) select {(_x select 0) isEqualTo _unit};
if (_seats isEqualTo []) exitWith {[]};
(_seats select 0) params ["_occupant","_role","_cargo","_path","_personTurret"];
_role = toLower _role;
if (_role == "driver") exitWith {[_vehicle,"driver","Driver"]};
private _cfg = configOf _vehicle;
{private _children = "true" configClasses (_cfg >> "Turrets");if (_x >= 0 && {_x < count _children}) then {_cfg = _children select _x;};} forEach _path;
private _override = getNumber (_cfg >> FIELDLINK_QVAR(radios,crewStation));
if (_role == "cargo" || {_personTurret && {_override != 1}} || {_path isEqualTo []}) exitWith {[]};
private _label = getText (_cfg >> "gunnerName");
if (_label == "") then {_label = _role;};
[_vehicle,"turret_" + (_path joinString "_"),_label]
