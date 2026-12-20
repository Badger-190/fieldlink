#include "\z\fieldlink\addons\main\script_function.hpp"
// Resolve on the server from the actual active item or backpack, not client radio requests.
params ["_unit","_class"];
if (_class != "" && {_class == ([_unit] call FIELDLINK_FUNC(radios,vehicleRadio))}) exitWith {FIELDLINK_LR_RANGE * FIELDLINK_VAR(radios,vehicleRangeCoefficient)};
private _longRange = ([_class] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE;
private _default = [5000,FIELDLINK_LR_RANGE] select _longRange;
private _range = getNumber (configFile >> "CfgWeapons" >> _class >> FIELDLINK_QVAR(radios,range));
private _backpack = unitBackpack _unit;
if (!isNull _backpack && {_class == (_backpack getVariable [FIELDLINK_QVAR(radios,identity),""])} && {_class != ""}) then {
    private _configured = getNumber (configOf _backpack >> FIELDLINK_QVAR(radios,range));
    if (_configured <= 0) then {_configured = FIELDLINK_LR_RANGE;};
    _range = _backpack getVariable [FIELDLINK_QVAR(radios,range),_configured];
};
if (!(_range isEqualType 0) || {!finite _range} || {_range <= 0}) then {_range = _default;};
private _coefficient = [FIELDLINK_VAR(radios,shortRangeCoefficient),FIELDLINK_VAR(radios,longRangeCoefficient)] select _longRange;
((_range max 500) min FIELDLINK_RADIO_MAX_NOMINAL_RANGE) * _coefficient * ([_unit] call FIELDLINK_FUNC(radios,boosterFactor))
