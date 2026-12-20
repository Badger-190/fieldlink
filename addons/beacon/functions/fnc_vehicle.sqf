#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_vehicle"];
if (!isServer || {isNull _vehicle} || {_vehicle getVariable ["fieldlink_beacon_supplied",false]} || {!alive _vehicle}) exitWith {};
if (!((_vehicle isKindOf "LandVehicle") || {_vehicle isKindOf "Air"} || {_vehicle isKindOf "Ship"})) exitWith {};
_vehicle setVariable ["fieldlink_beacon_supplied",true];
if (getNumber (configOf _vehicle >> "maximumLoad") <= 0) exitWith {};
_vehicle setVariable ["fieldlink_beacon_stored",true,true];
private _class = [configOf _vehicle,"fieldlink_beacon_class","fieldlink_rescue_beacon"] call FIELDLINK_FUNC(main,equipmentClass);
_vehicle setVariable ["fieldlink_beacon_storedClass",_class,true];
