#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
private _cfg = configOf _object;
if (getNumber (_cfg >> "isUav") == 1) exitWith {"uav"};
if (getNumber (_cfg >> "artilleryScanner") == 1) exitWith {"artillery"};
if (_object isKindOf "StaticWeapon") exitWith {"static"};
if (_object isKindOf "Tank" || {_object isKindOf "Wheeled_APC_F"}) exitWith {"armor"};
if (_object isKindOf "Helicopter") exitWith {"helicopter"};
if (_object isKindOf "Plane") exitWith {"plane"};
if (_object isKindOf "Ship") exitWith {"ship"};
if (_object isKindOf "Car") exitWith {"car"};
if (_object isKindOf "LandVehicle") exitWith {"land"};
if (_object isKindOf "Air") exitWith {"air"};
"equipment"
