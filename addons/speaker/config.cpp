#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(speaker) {
        name = FIELDLINK_ADDON_NAME(Speaker);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main", "A3_Structures_F", "fieldlink_voice", "cba_main", "cba_settings", "cba_common"};
        units[] = {"fieldlink_speaker_charge6", "fieldlink_speaker_charge6_gray", "fieldlink_speaker_charge6_pink", "fieldlink_speaker_charge6_blue", "fieldlink_speaker_charge6_purple", "fieldlink_speaker_charge6_red", "fieldlink_speaker_charge6_orange"};
        weapons[] = {"fieldlink_speaker_item_black","fieldlink_speaker_item_gray","fieldlink_speaker_item_pink","fieldlink_speaker_item_blue","fieldlink_speaker_item_purple","fieldlink_speaker_item_red","fieldlink_speaker_item_orange"};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgVehicles {
    class House_F;
    class fieldlink_speaker_charge6: House_F {
        scope = 2;
        scopeCurator = 2;
        displayName = "BBB Portable Speaker (Black)";
        author = FIELDLINK_AUTHOR;
        editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY);
        editorSubcategory = "fieldlink_equipment";
        model = FIELDLINK_QPATH(speaker,charge6.p3d);
        icon = "iconObject_1x1";
        vehicleClass = "Small_items";
        mapSize = 0.35;
        armor = 10;
        destrType = "DestructDefault";
        fuelCapacity = 0;
        fuelExplosionPower = 0;
        explosionEffect = "";
        class DestructionEffects {};
        simulation = "house";
        hiddenSelections[] = {"body", "details"};
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_black_co.paa), FIELDLINK_QPATH(speaker,details_black_co.paa)};
    };
    class fieldlink_speaker_charge6_gray: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Gray)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_gray_co.paa), FIELDLINK_QPATH(speaker,details_gray_co.paa)};
    };
    class fieldlink_speaker_charge6_pink: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Pink)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_pink_co.paa), FIELDLINK_QPATH(speaker,details_pink_co.paa)};
    };
    class fieldlink_speaker_charge6_blue: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Blue)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_blue_co.paa), FIELDLINK_QPATH(speaker,details_blue_co.paa)};
    };
    class fieldlink_speaker_charge6_purple: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Purple)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_purple_co.paa), FIELDLINK_QPATH(speaker,details_purple_co.paa)};
    };
    class fieldlink_speaker_charge6_red: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Red)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_red_co.paa), FIELDLINK_QPATH(speaker,details_red_co.paa)};
    };
    class fieldlink_speaker_charge6_orange: fieldlink_speaker_charge6 {
        displayName = "BBB Portable Speaker (Orange)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_orange_co.paa), FIELDLINK_QPATH(speaker,details_orange_co.paa)};
    };
};

class CfgFunctions {
 class fieldlink {tag = "fieldlink"; class speaker {
 FIELDLINK_REGISTER_FUNCTION(speaker,preInit);
 FIELDLINK_REGISTER_FUNCTION(speaker,postInit);
 FIELDLINK_REGISTER_FUNCTION(speaker,tick);
 FIELDLINK_REGISTER_FUNCTION(speaker,register);
 FIELDLINK_REGISTER_FUNCTION(speaker,needsUpdate);
 FIELDLINK_REGISTER_FUNCTION(speaker,controller);
 FIELDLINK_REGISTER_FUNCTION(speaker,controlPolicy);
 FIELDLINK_REGISTER_FUNCTION(speaker,transfer);
 FIELDLINK_REGISTER_FUNCTION(speaker,seats);
 FIELDLINK_REGISTER_FUNCTION(speaker,advance);
 FIELDLINK_REGISTER_FUNCTION(speaker,cabinOpening);
 FIELDLINK_REGISTER_FUNCTION(speaker,openingLevel);
 FIELDLINK_REGISTER_FUNCTION(speaker,playbackPolicy);
 FIELDLINK_REGISTER_FUNCTION(speaker,server);
 FIELDLINK_REGISTER_FUNCTION(speaker,bind);
 FIELDLINK_REGISTER_FUNCTION(speaker,ui);
 FIELDLINK_REGISTER_FUNCTION(speaker,ai);
 FIELDLINK_REGISTER_FUNCTION(speaker,ace);
 FIELDLINK_REGISTER_FUNCTION(speaker,occlusion);
 FIELDLINK_REGISTER_FUNCTION(speaker,acousticPath);
 FIELDLINK_REGISTER_FUNCTION(speaker,outdoorPath);
 FIELDLINK_REGISTER_FUNCTION(speaker,listenGain);
 };};
};
class Extended_PreInit_EventHandlers {class fieldlink_speaker {init = "call fieldlink_fnc_speaker_preInit";};};
class Extended_PostInit_EventHandlers {class fieldlink_speaker {init = "call fieldlink_fnc_speaker_postInit";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_speaker_server {allowedTargets = 2; jip = 0;};
 class fieldlink_fnc_speaker_ai {allowedTargets = 0; jip = 0;};
};};
class fieldlink_speaker_dialog {
 idd = 7860; movingEnable = 0; enableSimulation = 1;
 onUnload = "['unload'] call fieldlink_fnc_speaker_ui";
 onLoad = "['load',_this select 0] call fieldlink_fnc_speaker_ui";
 class controls {};
};

class CfgWeapons {
 class CBA_MiscItem; class CBA_MiscItem_ItemInfo;
 class fieldlink_speaker_item_black: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Black)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_gray: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Gray)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_gray";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_pink: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Pink)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_pink";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_blue: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Blue)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_blue";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_purple: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Purple)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_purple";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_red: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Red)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_red";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
 class fieldlink_speaker_item_orange: CBA_MiscItem {
  fl_emp_electronic = 1;
 scope = 2; scopeArsenal = 2; displayName = "BBB Portable Speaker (Orange)";
 model = FIELDLINK_QPATH(speaker,charge6.p3d);
 picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
 fieldlink_speaker_class = "fieldlink_speaker_charge6_orange";
 class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
};

class fieldlink_speaker_browser {type = 106; idc = -1; style = 0; deletable = 1; x = 0; y = 0; w = 1; h = 1; colorBackground[] = {0,0,0,0}; allowExternalURL = 0; url = "";};
