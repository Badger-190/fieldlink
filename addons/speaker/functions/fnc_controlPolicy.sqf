#include "\z\fieldlink\addons\main\script_function.hpp"
// Tokens can be objects or strings in tests. Returns exactly one controller token.
params ["_vehicle","_occupants","_driver","_aux","_auxDriver","_wearer","_holder","_leaseValid","_none"];
if (_vehicle) exitWith {
 if (count _occupants == 1) exitWith {_occupants select 0};
 if (_aux in _occupants && {_auxDriver isEqualTo _driver}) exitWith {_aux};
 if (_driver in _occupants) exitWith {_driver};
 _none
};
if (_wearer isNotEqualTo _none) exitWith {_wearer};
if (_leaseValid) exitWith {_holder};
_none
