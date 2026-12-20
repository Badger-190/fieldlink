#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_text",["_maximum",FIELDLINK_RADIO_MAX_CHANNEL]];
if (_text == "" || {count _text > 5}) exitWith {-1};
private _chars = toArray _text;
if ((_chars findIf {!(_x in [46,48,49,50,51,52,53,54,55,56,57])}) >= 0) exitWith {-1};
private _dot = _chars find 46;
if (_dot >= 0 && {_dot == 0 || {_dot != count _chars - 2} || {({_x == 46} count _chars) != 1}}) exitWith {-1};
private _whole = parseNumber (if (_dot < 0) then {_text} else {_text select [0,_dot]});
private _fraction = if (_dot < 0) then {0} else {parseNumber (_text select [_dot + 1,1])};
private _value = _whole * 10 + _fraction;
private _minimum = [FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
if (_value < _minimum || {_value > _maximum}) exitWith {-1};
_value
