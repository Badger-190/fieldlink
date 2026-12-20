#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure requester policy. Server supplies permissions and mission specialty.
params ["_permissions","_split","_specialty","_medevac"];
private _types = [];
private _both = "unassigned" in _permissions;
if ("rto" in _permissions || {_both}) then {
 if (!_split || {_both} || {_specialty == "JTAC"}) then {_types append ["CAS","Medevac","Transport","Air Resupply"];};
 if (!_split || {_both} || {_specialty == "Forward Observer"}) then {_types append ["Artillery Fire Mission","Ground Resupply"];};
};
if (_medevac && {"medic" in _permissions}) then {_types pushBackUnique "Medevac";};
_types
