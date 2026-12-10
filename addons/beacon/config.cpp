#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(beacon) {
        name = FIELDLINK_ADDON_NAME(Rescue Beacon);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main", "A3_Structures_F", "fieldlink_radios", "fieldlink_jamming", "cba_settings", "cba_keybinding", "cba_xeh"};
        units[] = {"fieldlink_rescue_beacon"};
        weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgVehicles {
    class House_F;
    class fieldlink_rescue_beacon: House_F {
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
