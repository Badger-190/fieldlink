#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_board","_start","_entry","_finish","_exit",["_n",4],["_outputs",[]]];
if (_outputs isEqualTo []) then {_outputs = [[_finish,_exit]];};
private _has = {params ["_mask","_bit"];(floor (_mask/_bit)) mod 2 == 1};
if (!([_board select _start,_entry] call _has)) exitWith {[false,[]]};
private _queue = [_start];private _seen = [_start];
while {_queue isNotEqualTo []} do {
 private _cell = _queue deleteAt 0;private _row = floor (_cell/_n);private _col = _cell mod _n;
 {
  _x params ["_next","_bit","_back","_allowed"];
  if (_allowed && {[_board select _cell,_bit] call _has} && {[_board select _next,_back] call _has} && {!(_next in _seen)}) then {_seen pushBack _next;_queue pushBack _next;};
 } forEach [[_cell-_n,1,4,_row>0],[_cell+1,2,8,_col<_n-1],[_cell+_n,4,1,_row<_n-1],[_cell-1,8,2,_col>0]];
};
[(_outputs findIf {!((_x select 0) in _seen) || {!([_board select (_x select 0),_x select 1] call _has)}}) == -1,_seen]
