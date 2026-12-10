#include "..\script_component.hpp"
if (!hasInterface) exitWith {};
if (isClass (configFile >> "CfgPatches" >> "ace_arsenal")) then {
    ["CBA_loadoutGet", {
        params ["_unit","_loadout","_extended"];
        if (_unit isNotEqualTo player) exitWith {};
        _extended set [FIELDLINK_QVAR(radios,loadout),[_unit] call FIELDLINK_FUNC(radios,snapshot)];
        [_loadout] call FIELDLINK_FUNC(radios,normalizeLoadout);
    }] call CBA_fnc_addEventHandler;
    ["CBA_preLoadoutSet", {
        params ["_unit","_loadout"];
        if (_unit isNotEqualTo player) exitWith {};
        FIELDLINK_VAR(radios,pendingRestore) = [];
        [_loadout] call FIELDLINK_FUNC(radios,normalizeLoadout);
    }] call CBA_fnc_addEventHandler;
    ["CBA_loadoutSet", {
        params ["_unit","_loadout","_extended"];
        if (_unit isNotEqualTo player) exitWith {};
        [_unit,_extended getOrDefault [FIELDLINK_QVAR(radios,loadout),[]]] call FIELDLINK_FUNC(radios,restore);
    }] call CBA_fnc_addEventHandler;
};
if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
    // Run after all postInit handlers so ACE's menu state has been initialized.
    [{
        if (isNil "ace_interact_menu_fnc_createAction" || {isNil "ace_interact_menu_fnc_addActionToClass"}) exitWith {};
        private _deploy = [FIELDLINK_QVAR(compat_ace,deployBooster),"Deploy booster antenna","",{["deploy"] call FIELDLINK_FUNC(radios,boosterRequest);},{[_player] call FIELDLINK_FUNC(radios,boosterAvailable)}] call ace_interact_menu_fnc_createAction;
        ["CAManBase",1,["ACE_SelfActions","ACE_Equipment"],_deploy,true] call ace_interact_menu_fnc_addActionToClass;
        private _collapse = [FIELDLINK_QVAR(compat_ace,collapseBooster),"Collapse booster antenna","",{["collapse",_target] call FIELDLINK_FUNC(radios,boosterRequest);},{[_player,_target] call FIELDLINK_FUNC(radios,boosterAvailable)}] call ace_interact_menu_fnc_createAction;
        [FIELDLINK_BOOSTER_OBJECT,0,["ACE_MainActions"],_collapse,true] call ace_interact_menu_fnc_addActionToClass;
        private _root = [FIELDLINK_QVAR(compat_ace,menu),"Fieldlink radios","",{}, {alive player && {([player] call FIELDLINK_FUNC(radios,inventory)) isNotEqualTo []}}] call ace_interact_menu_fnc_createAction;
        private _path = ["CAManBase",1,["ACE_SelfActions"],_root,true] call ace_interact_menu_fnc_addActionToClass;
        private _save = [FIELDLINK_QVAR(compat_ace,save),"Save radio settings","",{[true] call FIELDLINK_FUNC(compat_ace,profile);},{true}] call ace_interact_menu_fnc_createAction;
        private _restore = [FIELDLINK_QVAR(compat_ace,restore),"Restore radio settings","",{[false] call FIELDLINK_FUNC(compat_ace,profile);},{(profileNamespace getVariable [FIELDLINK_QVAR(radios,savedSettings),[]]) isNotEqualTo []}] call ace_interact_menu_fnc_createAction;
        ["CAManBase",1,_path,_save,true] call ace_interact_menu_fnc_addActionToClass;
        ["CAManBase",1,_path,_restore,true] call ace_interact_menu_fnc_addActionToClass;
    },[],0] call CBA_fnc_waitAndExecute;
};
