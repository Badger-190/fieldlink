#include "\z\fieldlink\addons\main\script_function.hpp"
// Invalid input fails closed. No evaluation of administrator-provided text.
params ["_text",["_unlimited",false]];
if (_unlimited) exitWith {-1};
if (!(_text isEqualType "") || {count _text == 0} || {count _text > 6} || {(toArray _text findIf {_x < 48 || {_x > 57}}) >= 0}) exitWith {0};
parseNumber _text
