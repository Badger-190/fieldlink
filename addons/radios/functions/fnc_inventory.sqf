#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
private _items = ((items _unit) + (assignedItems _unit)) select {getNumber (configFile >> "CfgWeapons" >> _x >> FIELDLINK_QVAR(radios,item)) == 1 && {([_x] call FIELDLINK_FUNC(radios,family)) != ""}};
private _backpack = unitBackpack _unit;
if (!isNull _backpack && {isClass (configFile >> "CfgWeapons" >> FIELDLINK_LR_BASE)} && {_backpack getVariable [FIELDLINK_QVAR(radios,builtin),getNumber (configOf _backpack >> FIELDLINK_QVAR(radios,builtin)) == 1]}) then {
    _items pushBack (_backpack getVariable [FIELDLINK_QVAR(radios,identity),FIELDLINK_LR_BASE]);
};
private _mounted = [_unit] call FIELDLINK_FUNC(radios,vehicleRadio);
if (_mounted != "") then {_items pushBackUnique _mounted;};
_items
