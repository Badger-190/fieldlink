#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
[] call FIELDLINK_FUNC(compat_ace,loadoutHooks);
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
        private _restore = [FIELDLINK_QVAR(compat_ace,restore),"Restore radio settings","",{[false] call FIELDLINK_FUNC(compat_ace,profile);},{((call FIELDLINK_FUNC(main,storageNamespace)) getVariable [FIELDLINK_QVAR(radios,savedSettings),[]]) isNotEqualTo []}] call ace_interact_menu_fnc_createAction;
        ["CAManBase",1,_path,_save,true] call ace_interact_menu_fnc_addActionToClass;
        ["CAManBase",1,_path,_restore,true] call ace_interact_menu_fnc_addActionToClass;
    },[],0] call CBA_fnc_waitAndExecute;
};
