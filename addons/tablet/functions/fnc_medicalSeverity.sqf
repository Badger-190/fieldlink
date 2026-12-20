#include "\z\fieldlink\addons\main\script_function.hpp"
// Fieldlink display categories, not ACE treatment/triage assignments.
params ["_alive","_down","_arrest","_hemorrhage","_bleeding","_injured",["_unstable",false]];
if (!_alive) exitWith {"black"};
if (_down || {_arrest} || {_hemorrhage >= 3} || {_unstable}) exitWith {"red"};
if (_bleeding || {_injured} || {_hemorrhage > 0}) exitWith {"yellow"};
"green"
