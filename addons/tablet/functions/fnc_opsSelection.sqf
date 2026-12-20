#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure click-to-place/edit state, independent of native map/UI events.
params ["_state","_mode",["_point",[]],["_hit",-1]];
_state params ["_points","_closed","_selected"]; _points = +_points;
if (_mode == "clear") exitWith {[[],false,-1]};
if (_mode == "undo" && {count _points > 0}) then {_points deleteAt (count _points-1); _closed = false; _selected = -1;};
if (_mode == "delete" && {_selected >= 0 && {_selected < count _points}}) then {_points deleteAt _selected; _selected = -1; if (count _points < 3) then {_closed = false;};};
if (_mode == "close" && {count _points >= 3}) then {_closed = true; _selected = -1;};
if (_mode == "click") then {
 if (_selected >= 0 && {_selected < count _points}) then {
  if (_hit != _selected) then {_points set [_selected,_point select [0,2]];}; _selected = -1;
 } else {
  if (!_closed && {_hit == 0} && {count _points >= 3}) then {_closed = true;} else {
   if (_hit >= 0) then {_selected = _hit;} else {if (!_closed && {count _points < 128}) then {_points pushBack (_point select [0,2]);};};
  };
 };
};
[_points,_closed,_selected]
