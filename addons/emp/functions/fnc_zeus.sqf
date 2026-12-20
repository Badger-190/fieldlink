#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_curator","_logic"];
if (!hasInterface || {_curator != getAssignedCuratorLogic player} || {isNull _logic}) exitWith {};
if (!(typeOf _logic in ["fieldlink_emp_zeus","fieldlink_emp_deviceZeus","fieldlink_emp_protectionZeus"])) exitWith {};
private _target = attachedTo _logic;
if (isNull _target && {(curatorMouseOver param [0,""]) == "OBJECT"}) then {_target = curatorMouseOver param [1,objNull];};
[_logic,_target] spawn {params ["_logic","_target"];sleep 0.2;[_logic,_target] call FIELDLINK_FUNC(emp,panel);};
