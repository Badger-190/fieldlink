#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_payload","_worldSize"];
if (!(_payload isEqualType []) || {count _payload != 5}) exitWith {false};
_payload params ["_type","_key","_text","_position","_token"];
if (!(_type in ["Move","Hold","Defend","Attack","Regroup","Withdraw"])) exitWith {false};
if (!(_key isEqualType "") || {count _key < 1} || {count _key > 100} || {!(_text isEqualType "")} || {count _text > 500} || {!(_token isEqualType "")} || {count _token < 1} || {count _token > 100}) exitWith {false};
if (!(_position isEqualType []) || {count _position != 3} || {!(_position isEqualTypeAll 0)}) exitWith {false};
(_position findIf {!finite _x}) < 0 && {(_position select 0) >= 0} && {(_position select 1) >= 0} && {(_position select 0) <= _worldSize} && {(_position select 1) <= _worldSize} && {abs (_position select 2) < 100000}
