#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure state transition. Deadline -1 never recovers, -2 requires repair.
params ["_old","_key","_type","_seconds","_strength","_now"];
private _until = if (_type == "repair") then {-2} else {if (_seconds == 0) then {-1} else {_now+_seconds}};
if (_old isNotEqualTo []) then {
 private _previous = _old select 1;
 if (_previous < 0) then {_until = _previous;_type = _old select 2;} else {if (_until >= 0) then {_until = _until max _previous;};};
 _strength = _strength max (_old select 3);
};
[_key,_until,_type,_strength]
