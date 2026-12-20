#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
if (isNull _unit || {_unit getVariable ["fieldlink_emp_bound",false]}) exitWith {};
_unit setVariable ["fieldlink_emp_bound",true];
_unit addEventHandler ["Take",{params ["_unit","_container","_item"];[_unit,_container,_item,true] remoteExecCall [FIELDLINK_QFUNC(emp,transfer),2];}];
_unit addEventHandler ["Put",{params ["_unit","_container","_item"];[_unit,_container,_item,false] remoteExecCall [FIELDLINK_QFUNC(emp,transfer),2];}];
_unit addEventHandler ["FiredMan",{
 params ["_unit","_weapon","_muzzle","_mode","_ammo","_magazine","_projectile"];
 if ([_unit,_weapon] call FIELDLINK_FUNC(main,empDisabled)) then {deleteVehicle _projectile;};
}];
