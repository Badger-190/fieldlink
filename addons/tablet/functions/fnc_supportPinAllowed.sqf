#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure local presentation policy. Requests still come from the authorized server feed.
params ["_row","_uid","_side","_branch","_role","_permissions"];
if (count _row < 10 || {_uid == ""}) exitWith {false};
if ((_row select 4) != _uid || {(_row select 1) != _side} || {(_row select 9) in ["Completed","Cancelled","Unable"]}) exitWith {false};
if ((_row select 6) == "Artillery Fire Mission") exitWith {"artillery" in _permissions};
_branch == "Air" && {_role in ["Pilot","Flight Commander","Squadron Commander"]} && {(_row select 6) in ["CAS","Transport","Medevac","Air Resupply"]}
