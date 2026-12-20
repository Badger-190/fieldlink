#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_target"];
if (isNull _unit || {isNull _target} || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious",false]} || {_unit distance _target > 4}) exitWith {false};
if ((_target getVariable ["fieldlink_emp_repairHits",[]]) isNotEqualTo []) exitWith {false};
if (isClass (configFile >> "CfgPatches" >> "ace_repair")) exitWith {(_unit getVariable ["ace_isEngineer",0]) in [true,1,2] && {"ToolKit" in items _unit}};
_unit getUnitTrait "engineer" || {"ToolKit" in items _unit}
