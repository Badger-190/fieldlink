#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_value"];
if (!(_value isEqualType []) || {count _value != 3}) exitWith {[]};
_value params ["_name","_colors","_teams"];
if (!(_name isEqualType "") || {count _name > 32} || {(toArray _name findIf {_x < 32}) >= 0}) exitWith {[]};
if (!(_colors isEqualType []) || {count _colors != 2} || {(_colors findIf {!(_x in ["MAIN","RED","GREEN","BLUE","YELLOW"])}) >= 0}) exitWith {[]};
if (!(_teams isEqualType []) || {count _teams != 2}) exitWith {[]};
private _valid = true; private _seen = []; private _copy = [];
{
 if (!(_x isEqualType []) || {count _x < 1} || {count _x > 12}) exitWith {_valid = false;};
 private _slots = [];
 {
  if (!(_x isEqualType []) || {!(count _x in [4,5])}) exitWith {_valid = false;};
  _x params ["_uid","_label","_medic","_rto"];
  if (!(_uid isEqualType "") || {count _uid > 64} || {!(_label isEqualType "")} || {count _label > 64} || {!(_medic isEqualType true)} || {!(_rto isEqualType true)} || {(toArray (_uid+_label) findIf {_x < 32}) >= 0}) exitWith {_valid = false;};
  if (_uid != "") then {if (_uid in _seen) then {_valid = false;} else {_seen pushBack _uid;};};
  // Migrate older dual-duty saves deterministically; Medic takes priority.
  if (_medic) then {_rto = false;};
  private _extra = _x param [4,""];
  if (!(_extra in ["","logistics","artillery"])) then {_valid = false;};
  private _slot = [_uid,_label,_medic,_rto];
  if (_extra != "") then {_slot = [_uid,_label,false,false,_extra];};
  _slots pushBack _slot;
 } forEach _x;
 _copy pushBack _slots;
} forEach _teams;
if (!_valid) exitWith {[]};
[_name,+_colors,_copy]
