#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure queue selection. Shuffle visits every entry once before repeating.
params ["_count","_current","_visited","_shuffle","_repeat",["_manual",false]];
if (_count<=0) exitWith {[-1,[]]};
if (!_shuffle) exitWith {private _next=_current+1;if (_next>=_count) then {_next=if (_repeat || {_manual}) then {0} else {-1};};[_next,[]]};
private _seen=(_visited select {_x>=0 && {_x<_count}}) arrayIntersect _visited;
_seen pushBackUnique _current;
private _choices=[];for "_i" from 0 to (_count-1) do {if !(_i in _seen) then {_choices pushBack _i;};};
if (_choices isEqualTo [] && {_repeat || {_manual}}) then {_seen=[_current];for "_i" from 0 to (_count-1) do {if (_i!=_current || {_count==1}) then {_choices pushBack _i;};};};
if (_choices isEqualTo []) exitWith {[-1,_seen]};
[selectRandom _choices,_seen]
