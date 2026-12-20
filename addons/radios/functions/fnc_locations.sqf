#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",player,[objNull]]];
private _result = [];
{
    private _location = _forEachIndex;
    private _index = 0;
    {
        if (getNumber (configFile >> "CfgWeapons" >> _x >> FIELDLINK_QVAR(radios,item)) == 1) then {
            _result pushBack [_location,_index,_x];
            _index = _index + 1;
        };
    } forEach _x;
} forEach [assignedItems _unit,uniformItems _unit,vestItems _unit,backpackItems _unit];
private _backpack = unitBackpack _unit;
if (!isNull _backpack && {_backpack getVariable [FIELDLINK_QVAR(radios,builtin),getNumber (configOf _backpack >> FIELDLINK_QVAR(radios,builtin)) == 1]}) then {
    _result pushBack [4,0,_backpack getVariable [FIELDLINK_QVAR(radios,identity),FIELDLINK_LR_BASE]];
};
_result
