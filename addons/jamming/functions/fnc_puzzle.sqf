#include "\z\fieldlink\addons\main\script_function.hpp"
// Snapshot the server settings into each board so changes affect new attempts only.
private _n = round (missionNamespace getVariable ["fieldlink_jamming_hackGrid",4]) max 3 min 6;
private _dual = (missionNamespace getVariable ["fieldlink_jamming_hackDual",false]) && {random 1 < 0.5};
private _row = floor random _n;private _endRow = floor random _n;
private _path = [_row*_n];private _col = 0;
while {_col < _n-1 || {_row != _endRow}} do {
 if (_col < _n-1 && {_row == _endRow || {random 1 < 0.6}}) then {_col = _col+1;} else {_row = _row + ([-1,1] select (_endRow > _row));};
 _path pushBack (_row*_n+_col);
};
private _board = [];for "_i" from 0 to (_n*_n-1) do {_board pushBack (selectRandom [3,5,6,9,10,12,7,11,13,14]);};
private _used = [];
private _add = {
 params ["_cell","_bit"];
 if (!(_cell in _used)) then {_used pushBack _cell;_board set [_cell,0];};
 private _mask = _board select _cell;
 if ((floor (_mask/_bit)) mod 2 == 0) then {_board set [_cell,_mask+_bit];};
};
private _link = {
 params ["_a","_b"];
 private _bit = [1,2,4,8] select ([-_n,1,_n,-1] find (_b-_a));
 [_a,_bit] call _add;
 [_b,[4,8,1,2] select ([1,2,4,8] find _bit)] call _add;
};
for "_i" from 1 to (count _path-1) do {[_path select (_i-1),_path select _i] call _link;};
private _start = _path select 0;private _finish = _path param [count _path-1];private _entry = 8;private _exit = 2;
[_start,_entry] call _add;[_finish,_exit] call _add;
private _outputs = [[_finish,_exit]];
if (_dual) then {
 private _otherRow = (_endRow+1+floor random (_n-1)) mod _n;
 private _cursor = _finish;
 while {_row != _otherRow} do {
  private _next = _cursor + (_n*([-1,1] select (_otherRow > _row)));
  [_cursor,_next] call _link;
  _cursor = _next;_row = floor (_cursor/_n);
 };
 [_cursor,2] call _add;_outputs pushBack [_cursor,2];
};
for "_turn" from 1 to (floor random 4) do {
 private _next = +_board;
 for "_i" from 0 to (_n*_n-1) do {_next set [(_i mod _n)*_n+_n-1-floor (_i/_n),[_board select _i] call fieldlink_fnc_jamming_rotate];};
 _board = _next;_start = (_start mod _n)*_n+_n-1-floor (_start/_n);
 _entry = [_entry] call fieldlink_fnc_jamming_rotate;
 _outputs = _outputs apply {[((_x select 0) mod _n)*_n+_n-1-floor ((_x select 0)/_n),[_x select 1] call fieldlink_fnc_jamming_rotate]};
};
_finish = (_outputs select 0) select 0;_exit = (_outputs select 0) select 1;
// Scramble all tiles, including branch pieces and distractors.
for "_i" from 0 to (_n*_n-1) do {
 for "_r" from 1 to (floor random 4) do {_board set [_i,[_board select _i] call fieldlink_fnc_jamming_rotate];};
};
// Never grant an already-connected starting board.
while {([_board,_start,_entry,_finish,_exit,_n,_outputs] call fieldlink_fnc_jamming_connected) select 0} do {
 _board set [_start,[_board select _start] call fieldlink_fnc_jamming_rotate];
};
[_board,_start,_entry,_finish,_exit,_n,_outputs]
