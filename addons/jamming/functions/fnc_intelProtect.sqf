#include "\z\fieldlink\addons\main\script_function.hpp"
// These engine effects are local. Run on every machine for physical intel only.
params ["_target"];
if (isNull _target || {(_target getVariable ["fieldlink_hacking_kind",""]) != "intel"}) exitWith {};
removeAllActions _target;
_target lockInventory true;
// Optional ACE flags do not require ACE to be installed.
_target setVariable ["ace_dragging_canDrag",false];
_target setVariable ["ace_dragging_canCarry",false];
_target setVariable ["ace_cargo_canLoad",false];
