#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure navigation stack. Permission changes invalidate old app destinations.
params ["_mode","_history","_current","_next","_allowed"];
private _stack = +_history;
if (_mode == "resume") exitWith {
 [[],["home",_current] select (_current in _allowed && {!(_current in ["branch","login","restore"])})]
};
if (_mode == "back") exitWith {
 private _target = "home"; private _found = false;
 while {count _stack > 0 && {!_found}} do {
  private _candidate = _stack deleteAt (count _stack-1);
  if (_candidate != _current && {_candidate in _allowed}) then {_target = _candidate; _found = true;};
 };
 [_stack,_target]
};
if (_current != _next && {_current in _allowed} && {_next in _allowed}) then {
 private _last = count _stack-1;
 if (_stack isEqualTo [] || {(_stack select _last) != _current}) then {_stack pushBack _current;};
 if (count _stack > 32) then {_stack deleteAt 0;};
};
[_stack,_next]
