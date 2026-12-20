#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic",["_device",objNull]];
if (!isServer || {isNull _logic}) exitWith {false};
if (!(_logic isKindOf "Logic")) then {
 if (isNull (_logic getVariable ["fieldlink_emp_device",objNull])) then {[_logic] call FIELDLINK_FUNC(emp,register);};
 _device = _logic;
 _logic = _device getVariable ["fieldlink_emp_device",objNull];
};
if (isNull _logic) exitWith {false};
if (serverTime < (_logic getVariable ["fieldlink_emp_next",-1])) exitWith {false};
if (!(_logic getVariable ["Reusable",false]) && {_logic getVariable ["fieldlink_emp_fired",false]}) exitWith {false};
_logic setVariable ["fieldlink_emp_fired",true,true];
_logic setVariable ["fieldlink_emp_next",serverTime+((_logic getVariable ["Cooldown",60]) max 1),true];
private _sources = synchronizedObjects _logic select {!(_x isKindOf "Logic") && {!(_x isKindOf "EmptyDetector")}};
if (!isNull _device) then {_sources = [_device];};
private _bound = _logic getVariable ["fieldlink_emp_source",objNull];
if (!isNull _bound) then {_sources = [_bound];};
if (_sources isEqualTo []) then {_sources = [_logic];};
{
 if (damage _x < 1) then {
 [getPosASL _x,_logic getVariable ["Radius",500],_logic getVariable ["Power",100],_logic getVariable ["Mode",-1],[_logic getVariable ["Vehicles",true],_logic getVariable ["Equipment",true],_logic getVariable ["Intercom",true]],_logic getVariable ["Effects",true],_sources select {!(_x isKindOf "Logic")} ] spawn FIELDLINK_FUNC(emp,pulse);
 };
} forEach _sources;
true
