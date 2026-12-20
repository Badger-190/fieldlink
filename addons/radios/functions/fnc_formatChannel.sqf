#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_channel"];
private _whole = floor (_channel / 10);
private _fraction = _channel mod 10;
if (_fraction == 0) exitWith {str _whole};
format ["%1.%2", _whole, _fraction]
