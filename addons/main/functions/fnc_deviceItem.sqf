#include "\z\fieldlink\addons\main\script_function.hpp"
// Shared client/server capability check. Child equipment inherits its device type.
params ["_unit","_kind",["_preferred",""]];
if (isNull _unit) exitWith {""};
private _items = (items _unit + assignedItems _unit) arrayIntersect (items _unit + assignedItems _unit);
_items = _items select {!([_unit,_x] call FIELDLINK_FUNC(main,empDisabled)) && {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_deviceType") == _kind}};
if (_preferred in _items) exitWith {_preferred};
_items sort true;
private _custom = _items select {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_uiProvider") != ""};
if (_custom isNotEqualTo []) exitWith {_custom select 0};
_items param [0,""]
