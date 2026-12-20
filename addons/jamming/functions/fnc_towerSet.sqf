#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only public scripting interface. Accepts a tower, its access anchor or its module.
params ["_target","_disabled",["_permanent",false],["_seconds",600],["_unit",objNull],["_reason","script"]];
if (!isServer || {isNull _target}) exitWith {false};
private _anchor = _target getVariable ["fieldlink_hacking_target",_target];
private _tower = _anchor getVariable ["fieldlink_hacking_tower",_anchor];
if (isNil {_tower getVariable "fieldlink_radios_towerId"}) exitWith {false};
_anchor = _tower getVariable ["fieldlink_hacking_anchor",objNull];
private _changed = (_tower getVariable ["fieldlink_hacking_disabled",false]) isNotEqualTo _disabled;
_tower setVariable ["fieldlink_hacking_disabled",_disabled,true];
_tower setVariable ["fieldlink_hacking_recoverAt",if (_disabled && {!_permanent} && {_seconds > 0}) then {serverTime+_seconds} else {-1}];
if (!isNull _anchor) then {
 _anchor setVariable ["fieldlink_hacking_disabled",_disabled,true];
 _anchor setVariable ["fieldlink_hacking_permanent",_disabled && {_permanent},true];
 _anchor setVariable ["fieldlink_hacking_disabledSide",if (isNull _unit) then {sideUnknown} else {side group _unit},true];
 _anchor setVariable ["fieldlink_hacking_revision",(_anchor getVariable ["fieldlink_hacking_revision",0])+1,true];
};
if (_changed) then {[[_anchor,_tower] select (isNull _anchor),["restored","disabled"] select _disabled,_unit,_reason] call fieldlink_fnc_jamming_hackEvent;};
call fieldlink_fnc_radios_towerTick;
true
