#include "\z\fieldlink\addons\main\script_function.hpp"
// Voice-only virtual intercom membership. Physical cabin/music acoustics stay unchanged.
params ["_unit"];
private _vehicle = _unit getVariable ["fieldlink_infantryPhone_vehicle",objNull];
if (!isNull _vehicle && {(_vehicle getVariable ["fieldlink_infantryPhone_user",objNull]) isEqualTo _unit} && {[_unit,_vehicle,FIELDLINK_INFANTRY_PHONE_RANGE] call FIELDLINK_FUNC(voice,infantryPhoneEligible)}) exitWith {[_vehicle,FIELDLINK_CABIN_ARMOR,true]};
[_unit] call FIELDLINK_FUNC(voice,vehicleProfile)
