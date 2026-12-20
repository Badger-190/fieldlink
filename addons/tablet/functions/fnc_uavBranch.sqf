#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure branch policy. Extra class matches are additive, never grant non-drone access.
params ["_branch","_air","_ground","_quadcopter",["_extra",false]];
if !(_branch in ["Infantry","Armor","Air"]) exitWith {false};
_extra || {switch (_branch) do {case "Infantry": {_quadcopter}; case "Armor": {_ground}; case "Air": {_air && {!_quadcopter}}; default {false};}}
