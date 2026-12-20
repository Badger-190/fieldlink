#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_drone","_branch"];
if (isNull _unit || {isNull _drone} || {!alive _drone} || {!unitIsUAV _drone} || {side group _unit != side _drone}) exitWith {false};
private _text = missionNamespace getVariable ["fieldlink_tablet_uavClasses"+_branch,""];
private _classes = (_text select [0,16000]) splitString (toString [44,59,32,9,13,10]);
private _extra = (_classes findIf {isClass (configFile >> "CfgVehicles" >> _x) && {_drone isKindOf _x}}) >= 0;
[_branch,_drone isKindOf "Air",_drone isKindOf "LandVehicle",_drone isKindOf "UAV_01_base_F",_extra] call FIELDLINK_FUNC(tablet,uavBranch)
