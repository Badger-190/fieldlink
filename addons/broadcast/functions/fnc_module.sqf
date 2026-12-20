#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic"];
if (!hasInterface || {isNull getAssignedCuratorLogic player}) exitWith {};
private _target = attachedTo _logic;
if (isNull _target) then {_target = (nearestObjects [_logic,["RuggedTerminal_01_communications_hub_F"],10]) param [0,objNull];};
if (isNull _target || {!(_target isKindOf "RuggedTerminal_01_communications_hub_F")}) exitWith {systemChat "Place Configure Broadcast Station on a communications hub.";deleteVehicle _logic;};
["open",_target] call FIELDLINK_FUNC(broadcast,ui);deleteVehicle _logic;
