#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_class"];
private _cfg = configFile >> "CfgWeapons" >> _class;
if (!isClass _cfg) then {_cfg = configFile >> "CfgVehicles" >> _class;};
if (getNumber (_cfg >> "fl_emp_electronic") == 1 || {getNumber (_cfg >> "fieldlink_personal") == 1} || {isNumber (_cfg >> "fl_emp_resistance")} || {getNumber (_cfg >> "fieldlink_radios_item") == 1} || {getText (_cfg >> "fieldlink_deviceType") != ""} || {getNumber (_cfg >> "fieldlink_radios_range") > 0}) exitWith {true};
private _kind = [_class] call BIS_fnc_itemType;
if ((_kind param [1,""]) in ["NVGoggles","GPS","UAVTerminal","LaserDesignator","MineDetector","LaserPointer","Flashlight"]) exitWith {true};
private _modes = "true" configClasses (_cfg >> "ItemInfo" >> "OpticsModes");
(_modes findIf {private _v = getArray (_x >> "visionMode");"Ti" in _v || {"NVG" in _v}}) >= 0
