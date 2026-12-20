#include "\z\fieldlink\addons\main\script_function.hpp"
// Binding is encoded in hidden inventory variants, so ordinary loot/cargo/save flows retain it.
params ["_unit"];
if (!isServer || {isNull _unit}) exitWith {};
private _side = _unit getVariable ["fieldlink_personal_lastSide",side group _unit];
if (alive _unit) then {_side = side group _unit;_unit setVariable ["fieldlink_personal_lastSide",_side];};
private _index = [west,east,independent,civilian] find _side;
if (_index < 0) exitWith {};
{
 private _base = _x;
 private _bound = [_base,_index] call FIELDLINK_FUNC(beacon,personalVariant);
 if (_bound != "" && {_bound != _base}) then {
  private _before = {_x == _bound} count items _unit;
  _unit removeItem _base;
  _unit addItem _bound;
  if (({_x == _bound} count items _unit) == _before) then {_unit addItem _base;};
 };
} forEach ((items _unit) select {getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal") == 1 && {getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal_side") < 0}});
