#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_save",true,[true]]];
if (!hasInterface || {isNull player}) exitWith {};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {};
if (_save) then {
    if (FIELDLINK_VAR(radios,pendingRestore) isNotEqualTo [] || {(([player] call FIELDLINK_FUNC(radios,inventory)) findIf {[_x] call FIELDLINK_FUNC(radios,isPrototype)}) >= 0}) exitWith {systemChat "Fieldlink: wait for radio assignment/restoration before saving.";};
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [FIELDLINK_QVAR(radios,savedSettings),[player] call FIELDLINK_FUNC(radios,snapshot)];
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_radios_savedChannels",["SR","LR"] apply {["export",_x] call FIELDLINK_FUNC(radios,channels)}];
    if !(call FIELDLINK_FUNC(main,storageFlush)) exitWith {};
    systemChat "Fieldlink: radio settings saved to the Fieldlink saves folder.";
} else {
    private _channels = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_radios_savedChannels",[]];
    if (_channels isEqualType [] && {count _channels == 2}) then {{["restore",_x,_channels select _forEachIndex] call FIELDLINK_FUNC(radios,channels);} forEach ["SR","LR"];};
    [player,(call FIELDLINK_FUNC(main,storageNamespace)) getVariable [FIELDLINK_QVAR(radios,savedSettings),[]]] call FIELDLINK_FUNC(radios,restore);
};
