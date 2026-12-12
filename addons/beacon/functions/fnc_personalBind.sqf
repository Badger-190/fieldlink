#include "..\script_component.hpp"
// Binding is encoded in hidden inventory variants, so ordinary loot/cargo/save flows retain it.
params ["_unit"];
if (!isServer || {isNull _unit}) exitWith {};
private _side = _unit getVariable ["fieldlink_personal_lastSide",side group _unit];
if (alive _unit) then {_side = side group _unit;_unit setVariable ["fieldlink_personal_lastSide",_side];};
private _index = [west,east,independent,civilian] find _side;
if (_index < 0) exitWith {};
{
 private _base = "fieldlink_personal_"+_x;
 private _bound = format ["%1_%2",_base,_index];
 // Same-sized replacement, never silently drop the item if adding fails.
 {
  private _before = {_x == _bound} count items _unit;
  _unit removeItem _base;
  _unit addItem _bound;
  if (({_x == _bound} count items _unit) == _before) then {_unit addItem _base;};
 } forEach ((items _unit) select {_x == _base});
} forEach ["green","grey"];
