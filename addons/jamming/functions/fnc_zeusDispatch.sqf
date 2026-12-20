#include "\z\fieldlink\addons\main\script_function.hpp"
// Called by the placing curator's local event, never by module-locality assumptions.
params ["_curator","_logic"];
if (!hasInterface || {_curator isNotEqualTo getAssignedCuratorLogic player} || {!local _curator} || {isNull _logic}) exitWith {};
private _type = typeOf _logic;
if (!(_type in ["fieldlink_jammerZeus","fieldlink_intelZeus","fieldlink_towerToggleZeus"]) || {_logic getVariable ["fieldlink_jamming_dispatched",false]}) exitWith {};
_logic setVariable ["fieldlink_jamming_dispatched",true];
private _target = attachedTo _logic;
if (isNull _target) then {
 private _hover = curatorMouseOver;
 if ((_hover param [0,""]) == "OBJECT") then {_target = _hover param [1,objNull];};
};
if (_target isEqualTo _logic) then {_target = objNull;};
[_logic,_target,_curator,_type] spawn {
 params ["_logic","_target","_curator","_type"];
 // Allow attachment, network registration and the placement UI to settle.
 sleep 0.2;
 if (isNull _logic || {_curator isNotEqualTo getAssignedCuratorLogic player}) exitWith {};
 [["objectiveZeus","zeusCreate"] select (_type == "fieldlink_jammerZeus"),_logic,[_target,_curator]] call fieldlink_fnc_jamming_request;
};
