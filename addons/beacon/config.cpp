#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(beacon) {
        name = FIELDLINK_ADDON_NAME(Rescue Beacon);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main", "A3_Structures_F", "fieldlink_radios", "fieldlink_jamming", "cba_settings", "cba_keybinding", "cba_xeh", "cba_common"};
        units[] = {"fieldlink_rescue_beacon"};
        weapons[] = {"fieldlink_personal_green", "fieldlink_personal_grey"};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class fieldlink_personal_green: CBA_MiscItem {
        baseWeapon = "fieldlink_personal_green";
        ace_arsenal_uniqueBase = "fieldlink_personal_green";
        scope = 2; scopeArsenal = 2;
        displayName = "Fieldlink Personal Rescue Beacon (Green)";
        author = FIELDLINK_AUTHOR;
        model = FIELDLINK_QPATH(beacon,personal_green.p3d);
        picture = FIELDLINK_QPATH(beacon,personal_green_icon.paa);
        descriptionShort = "Personal rescue transmitter with red and IR SOS strobes. Retains its original side when captured.";
        fieldlink_personal = 1;
        fieldlink_personal_side = -1;
        fieldlink_personal_object = "fieldlink_personal_beacon";
        fieldlink_personal_texture = FIELDLINK_QPATH(beacon,personal_green_co.paa);
        fieldlink_personal_variants[] = {"fieldlink_personal_green_0","fieldlink_personal_green_1","fieldlink_personal_green_2","fieldlink_personal_green_3"};
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 4;};
    };
    class fieldlink_personal_green_0: fieldlink_personal_green {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 0;};
    class fieldlink_personal_green_1: fieldlink_personal_green {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 1;};
    class fieldlink_personal_green_2: fieldlink_personal_green {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 2;};
    class fieldlink_personal_green_3: fieldlink_personal_green {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 3;};
    class fieldlink_personal_grey: CBA_MiscItem {
        baseWeapon = "fieldlink_personal_grey";
        ace_arsenal_uniqueBase = "fieldlink_personal_grey";
        scope = 2; scopeArsenal = 2;
        displayName = "Fieldlink Personal Rescue Beacon (Grey)";
        author = FIELDLINK_AUTHOR;
        model = FIELDLINK_QPATH(beacon,personal_grey.p3d);
        picture = FIELDLINK_QPATH(beacon,personal_grey_icon.paa);
        descriptionShort = "Personal rescue transmitter with red and IR SOS strobes. Retains its original side when captured.";
        fieldlink_personal = 1;
        fieldlink_personal_side = -1;
        fieldlink_personal_object = "fieldlink_personal_beacon";
        fieldlink_personal_texture = FIELDLINK_QPATH(beacon,personal_grey_co.paa);
        fieldlink_personal_variants[] = {"fieldlink_personal_grey_0","fieldlink_personal_grey_1","fieldlink_personal_grey_2","fieldlink_personal_grey_3"};
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 4;};
    };
    class fieldlink_personal_grey_0: fieldlink_personal_grey {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 0;};
    class fieldlink_personal_grey_1: fieldlink_personal_grey {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 1;};
    class fieldlink_personal_grey_2: fieldlink_personal_grey {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 2;};
    class fieldlink_personal_grey_3: fieldlink_personal_grey {scope = 1; scopeArsenal = 0; fieldlink_personal_side = 3;};
};
class CfgVehicles {
    class House_F;
    class fieldlink_personal_beacon: House_F {
        fl_emp_electronic = 1;
        scope = 1; scopeCurator = 0;
        displayName = "Personal rescue beacon";
        model = FIELDLINK_QPATH(beacon,personal_green.p3d);
        hiddenSelections[] = {"body"};
        hiddenSelectionsTextures[] = {FIELDLINK_QPATH(beacon,personal_green_co.paa)};
        armor = 5; destrType = "DestructNo"; simulation = "house";
        mapSize = 0.1;
        class ACE_Actions {
            class ACE_MainActions {
                displayName = "Personal rescue beacon";
                distance = FIELDLINK_PERSONAL_INTERACTION_RANGE;
                position = "[0,0,0.35]";
                condition = "alive _target";
            };
        };
    };
    class fieldlink_rescue_beacon: House_F {
        fl_emp_electronic = 1;
        scope = 2;
        scopeCurator = 2;
        displayName = "Fieldlink Vehicle Rescue Beacon";
        author = FIELDLINK_AUTHOR;
        editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY);
        editorSubcategory = "fieldlink_equipment";
        model = FIELDLINK_QPATH(beacon,rescue_beacon.p3d);
        icon = "iconObject_1x1";
        vehicleClass = "Small_items";
        armor = 20;
        destrType = "DestructNo";
        simulation = "house";
        mapSize = 0.4;
        class AnimationSources {
            class deploy { source = "user"; animPeriod = 2; initPhase = 0; };
        };
    };
};
class CfgFunctions {class fieldlink {class beacon {
 FIELDLINK_REGISTER_FUNCTION(beacon,personalBind);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalVariant);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalServer);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalTick);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalClient);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalAce);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalPulse);
 FIELDLINK_REGISTER_FUNCTION(beacon,personalLights);
 FIELDLINK_REGISTER_FUNCTION(beacon,preInit);
 FIELDLINK_REGISTER_FUNCTION(beacon,condition);
 FIELDLINK_REGISTER_FUNCTION(beacon,map);
 FIELDLINK_REGISTER_FUNCTION(beacon,mapSave);
 FIELDLINK_REGISTER_FUNCTION(beacon,available);
 FIELDLINK_REGISTER_FUNCTION(beacon,request);
 FIELDLINK_REGISTER_FUNCTION(beacon,response);
 FIELDLINK_REGISTER_FUNCTION(beacon,init);
 FIELDLINK_REGISTER_FUNCTION(beacon,server);
 FIELDLINK_REGISTER_FUNCTION(beacon,register);
 FIELDLINK_REGISTER_FUNCTION(beacon,vehicle);
 FIELDLINK_REGISTER_FUNCTION(beacon,tick);
 FIELDLINK_REGISTER_FUNCTION(beacon,placement);
 FIELDLINK_REGISTER_FUNCTION(beacon,placementTick);
 FIELDLINK_REGISTER_FUNCTION(beacon,toolDraw);
 FIELDLINK_REGISTER_FUNCTION(beacon,toolApp);
};};};
class Extended_PreInit_EventHandlers {class fieldlink_beacon {init = "call fieldlink_fnc_beacon_preInit";};};
class Extended_PostInit_EventHandlers {class fieldlink_beacon {init = "call fieldlink_fnc_beacon_init";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_beacon_personalServer {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_beacon_server {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_beacon_response {allowedTargets = 1;jip = 0;};
};};

class CfgSounds {
 class fieldlink_beacon_alert {
  name = "Fieldlink rescue beacon alert";
  sound[] = {FIELDLINK_QPATH(beacon,beacon_alert.wav),1.6,1};
  titles[] = {};
 };
};
