#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure state mutation after server ownership, audience and revision authorization.
params ["_state","_record","_slot","_minimum","_maximum"];
if (count _state != 10 || {!(count _record in [6,9])} || {!(_slot in [0,1])} || {(_record select 1) < _minimum} || {(_record select 1) > _maximum}) exitWith {[]};
private _result = +_state;
_result set [_slot,_record select 1];
_result set [[2,4] select _slot,_record select 5];
_result set [[3,5] select _slot,_record select 4];
_result
