#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_obj"];
if (!isNull (_obj getVariable ["fieldlink_jamming_mover",objNull])) exitWith {""};
if (isNull _obj || {!alive _obj && {(_obj getVariable ["fieldlink_hacking_kind",""]) != "tower"}}) exitWith {""};
private _kind = _obj getVariable ["fieldlink_hacking_kind",""];
if (_kind == "tower") exitWith {
 if (!(_obj getVariable ["fieldlink_hacking_available",true])) exitWith {""};
 if (!(_obj getVariable ["fieldlink_hacking_disabled",false])) exitWith {"disable"};
 if (_obj getVariable ["fieldlink_hacking_permanent",false]) exitWith {""};
 private _side = _obj getVariable ["fieldlink_hacking_disabledSide",sideUnknown];
 if (_side == sideUnknown || {_side == side group _unit} || {(side group _unit) getFriend _side >= 0.6}) exitWith {""};
 "restore"
};
if (_kind == "intel") exitWith {
 ["intel",""] select ((side group _unit) in (_obj getVariable ["fieldlink_hacking_unlocked",[]]))
};
if (!isNil {_obj getVariable "fieldlink_jamming_id"}) exitWith {"jammer"};
""
