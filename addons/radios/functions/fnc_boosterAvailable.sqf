#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit",["_target",objNull]];
if (isNull _unit || {!alive _unit} || {!isNull objectParent _unit}) exitWith {false};
if (!(([_unit,FIELDLINK_VOICE_DEFAULT_LEVEL] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {false};
if (isNull _target) exitWith {([_unit,"Booster"] call FIELDLINK_FUNC(main,deviceItem)) != ""};
alive _target && {_target getVariable [FIELDLINK_QVAR(radios,boosterDeployed),false]} && {_unit distance _target <= 3}
