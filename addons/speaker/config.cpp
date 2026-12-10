#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(speaker) {
        name = FIELDLINK_ADDON_NAME(Speaker);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main", "A3_Structures_F"};
        units[] = {"fieldlink_speaker_charge6", "fieldlink_speaker_charge6_gray", "fieldlink_speaker_charge6_pink", "fieldlink_speaker_charge6_blue", "fieldlink_speaker_charge6_purple", "fieldlink_speaker_charge6_red", "fieldlink_speaker_charge6_orange"};
        weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgVehicles {
    class House_F;
    class fieldlink_speaker_charge6: House_F {
        scope = 2;
        scopeCurator = 2;
        displayName = "JBL Charge 6 (Black)";
        author = FIELDLINK_AUTHOR;
        editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY);
        editorSubcategory = "fieldlink_equipment";
        model = FIELDLINK_QPATH(speaker,charge6.p3d);
        icon = "iconObject_1x1";
        vehicleClass = "Small_items";
        mapSize = 0.35;
        armor = 10;
        destrType = "DestructNo";
        simulation = "house";
        hiddenSelections[] = {"body", "details"};
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_black_co.paa), FIELDLINK_QPATH(speaker,details_black_co.paa)};
    };
    class fieldlink_speaker_charge6_gray: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Gray)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_gray_co.paa), FIELDLINK_QPATH(speaker,details_gray_co.paa)};
    };
    class fieldlink_speaker_charge6_pink: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Pink)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_pink_co.paa), FIELDLINK_QPATH(speaker,details_pink_co.paa)};
    };
    class fieldlink_speaker_charge6_blue: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Blue)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_blue_co.paa), FIELDLINK_QPATH(speaker,details_blue_co.paa)};
    };
    class fieldlink_speaker_charge6_purple: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Purple)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_purple_co.paa), FIELDLINK_QPATH(speaker,details_purple_co.paa)};
    };
    class fieldlink_speaker_charge6_red: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Red)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_red_co.paa), FIELDLINK_QPATH(speaker,details_red_co.paa)};
    };
    class fieldlink_speaker_charge6_orange: fieldlink_speaker_charge6 {
        displayName = "JBL Charge 6 (Orange)";
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(speaker,body_orange_co.paa), FIELDLINK_QPATH(speaker,details_orange_co.paa)};
    };
};
