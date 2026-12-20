#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_payload"];
if (!(_payload isEqualType []) || {count _payload != 5}) exitWith {false};
_payload params ["_type","_target","_text","_attach","_token"];
if (!(_type isEqualType "") || {!(_type in ["player","squad","side"])} || {!(_target isEqualType "")} || {count _target > 100} || {!(_text isEqualType "")} || {count _text > 500} || {!(_attach isEqualType true)} || {!(_token isEqualType "")} || {count _token < 1} || {count _token > 100}) exitWith {false};
if (_type != "side" && {_target == ""}) exitWith {false};
(toArray _text findIf {_x > 32}) >= 0
