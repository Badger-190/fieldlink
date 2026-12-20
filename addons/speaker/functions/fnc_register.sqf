#include "\z\fieldlink\addons\main\script_function.hpp"
// Local registry on each machine; creation subscription precedes startup catch-up.
params ["_object"];
if (isNull _object) exitWith {};
if (_object isKindOf "fieldlink_speaker_charge6" || {_object isKindOf "LandVehicle"} || {_object isKindOf "Air"} || {_object isKindOf "Ship"}) then {
 fieldlink_speaker_registry pushBackUnique _object;
};
