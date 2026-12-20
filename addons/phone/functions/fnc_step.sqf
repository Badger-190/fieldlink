#include "\z\fieldlink\addons\main\script_function.hpp"
private _snake = +FIELDLINK_VAR(phone,snake);
private _direction = FIELDLINK_VAR(phone,nextDirection);
FIELDLINK_VAR(phone,direction) = _direction;
FIELDLINK_VAR(phone,turnQueued) = false;
private _head = _snake select 0;
private _next = [(_head select 0)+(_direction select 0),(_head select 1)+(_direction select 1)];
private _eat = _next isEqualTo FIELDLINK_VAR(phone,food);
private _body = +_snake;
if (!_eat) then {_body deleteAt (count _body - 1);};
if ((_next select 0) < 0 || {(_next select 0) >= FIELDLINK_PHONE_COLUMNS} || {(_next select 1) < 0} || {(_next select 1) >= FIELDLINK_PHONE_ROWS} || {_next in _body}) exitWith {FIELDLINK_VAR(phone,over) = true;FIELDLINK_VAR(phone,paused) = true;};
_body insert [0,[_next]];
FIELDLINK_VAR(phone,snake) = _body;
if (_eat) then {
    FIELDLINK_VAR(phone,score) = FIELDLINK_VAR(phone,score) + 10;
    playSound "fieldlink_phone_eat";
    if (FIELDLINK_VAR(phone,score) > FIELDLINK_VAR(phone,highScore)) then {
        FIELDLINK_VAR(phone,highScore) = FIELDLINK_VAR(phone,score);
        (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [FIELDLINK_QVAR(phone,highScore),FIELDLINK_VAR(phone,highScore)];
        call FIELDLINK_FUNC(main,storageFlush);
    };
    private _free = [];
    for "_row" from 0 to (FIELDLINK_PHONE_ROWS - 1) do {for "_column" from 0 to (FIELDLINK_PHONE_COLUMNS - 1) do {if (!([_column,_row] in _body)) then {_free pushBack [_column,_row];};};};
    if (_free isEqualTo []) then {FIELDLINK_VAR(phone,over) = true;FIELDLINK_VAR(phone,paused) = true;} else {FIELDLINK_VAR(phone,food) = selectRandom _free;};
};
