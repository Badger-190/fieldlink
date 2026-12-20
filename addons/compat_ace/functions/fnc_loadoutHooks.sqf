#include "\z\fieldlink\addons\main\script_function.hpp"
// Register in Eden as well as missions; saved equipment is independent of player identity.
if (missionNamespace getVariable ["fieldlink_loadoutHooks",false]) exitWith {};
missionNamespace setVariable ["fieldlink_loadoutHooks",true];

    ["CBA_loadoutGet", {
        params ["_unit","_loadout","_extended"];
        [_loadout] call FIELDLINK_FUNC(radios,normalizeLoadout);
        if (is3DEN || {_unit isNotEqualTo player}) exitWith {};
        _extended set [FIELDLINK_QVAR(radios,loadout),[_unit] call FIELDLINK_FUNC(radios,snapshot)];
    }] call CBA_fnc_addEventHandler;
    ["CBA_preLoadoutSet", {
        params ["_unit","_loadout"];
        [_loadout] call FIELDLINK_FUNC(radios,normalizeLoadout);
        if (is3DEN || {_unit isNotEqualTo player}) exitWith {};
        FIELDLINK_VAR(radios,pendingRestore) = [];
    }] call CBA_fnc_addEventHandler;
    ["CBA_loadoutSet", {
        params ["_unit","_loadout","_extended"];
        if (is3DEN || {_unit isNotEqualTo player}) exitWith {};
        [_unit,_extended getOrDefault [FIELDLINK_QVAR(radios,loadout),[]]] call FIELDLINK_FUNC(radios,restore);
    }] call CBA_fnc_addEventHandler;
