#include "\z\fieldlink\addons\main\script_function.hpp"
// [vehicle, acoustic class, exposed seat]. Classes: open, ordinary cabin, armor, aircraft.
params [["_unit",objNull,[objNull]],["_vehicle",objNull,[objNull]]];
// Optional vehicle resolves an empty cabin without requiring an occupant.
if (isNull _vehicle) then {_vehicle = objectParent _unit;};
if (isNull _vehicle) exitWith {[objNull,FIELDLINK_CABIN_OPEN,true]};
private _cfg = configOf _vehicle;
private _mode = _vehicle getVariable [FIELDLINK_QVAR(voice,vehicleMode),-1];
if (!(_mode in [0,1,2,3,4]) && {isNumber (_cfg >> FIELDLINK_QVAR(voice,vehicleMode))}) then {_mode = getNumber (_cfg >> FIELDLINK_QVAR(voice,vehicleMode));};
if (!(_mode in [0,1,2,3,4])) then {
    _mode = FIELDLINK_CABIN_OPEN;
    if (_vehicle isKindOf "Car") then {_mode = FIELDLINK_CABIN_CAR;};
    if (_vehicle isKindOf "Tank" || {_vehicle isKindOf "Wheeled_APC_F"}) then {_mode = FIELDLINK_CABIN_ARMOR;};
    if (_vehicle isKindOf "Air") then {_mode = FIELDLINK_CABIN_AIR;};
    if (_vehicle isKindOf "Heli_Light_01_base_F" || {getNumber (_cfg >> FIELDLINK_QVAR(voice,openAircraft)) == 1}) then {_mode = FIELDLINK_CABIN_OPEN_AIR;};
    if (_vehicle isKindOf "StaticWeapon" || {_vehicle isKindOf "Quadbike_01_base_F"} || {_vehicle isKindOf "LSV_01_base_F"} || {_vehicle isKindOf "LSV_02_base_F"}) then {_mode = FIELDLINK_CABIN_OPEN;};
    if (_mode == FIELDLINK_CABIN_CAR && {toLower getText (_cfg >> "attenuationEffectType") in ["opencarattenuation","openattenuation"]}) then {_mode = FIELDLINK_CABIN_OPEN;};
};
private _exposed = _mode in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR] || {!isNull _unit && {isTurnedOut _unit}};
// Configured open gunner/cargo seats on ordinary vehicles do not inherit cabin muffling.
if (_mode == FIELDLINK_CABIN_CAR && {!isNull _unit}) then {
    private _seat = (fullCrew _vehicle) select {(_x select 0) isEqualTo _unit};
    if (_seat isNotEqualTo []) then {
        private _path = (_seat select 0) select 3;
        private _seatCfg = _cfg;
        {private _turrets = "true" configClasses (_seatCfg >> "Turrets");if (_x >= 0 && {_x < count _turrets}) then {_seatCfg = _turrets select _x;};} forEach _path;
        if (getNumber (_seatCfg >> FIELDLINK_QVAR(voice,openSeat)) == 1 || {toLower getText (_seatCfg >> "attenuationEffectType") in ["opencarattenuation","openattenuation"]}) then {_exposed = true;};
    };
};
[_vehicle,_mode,_exposed]
