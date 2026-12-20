#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_uid","_role","_targets"];
if (_role == "Battlefield Commander") exitWith {["side"]};
private _own = _targets select {(_x select 0) == "formation:"+_uid || {(_x param [5,""]) == _uid && {(_x param [3,""]) == (["squad","platoon"] select (_role in ["Platoon Leader","Squadron Commander"]))}}};
if (_own isNotEqualTo []) exitWith {[_own select 0 select 0]};
private _scope = ""; private _size = 1e9;
{if ((_x select 0) find "formation:" == 0 && {_uid in (_x select 2)} && {count (_x select 2) < _size}) then {_scope = _x select 0; _size = count (_x select 2);};} forEach _targets;
if (_scope == "") then {[]} else {[_scope]}
