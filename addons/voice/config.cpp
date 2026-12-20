#include "script_component.hpp"

class CfgPatches {
    class FIELDLINK_ADDON(voice) {
        name = FIELDLINK_ADDON_NAME(Local Voice);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {FIELDLINK_STRINGIFY(FIELDLINK_MAIN_ADDON), "A3_UI_F", "A3_Data_F_Hook", "A3_Structures_F_Items_Food", "cba_main", "cba_xeh", "cba_keybinding", "cba_settings"};
        units[] = {};
        weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgVehicles {
    class Land_Can_V3_F;
    // Reuse only the vanilla PhysX geometry, never expose a usable inventory item.
    class fieldlink_infantryPhoneEndpoint: Land_Can_V3_F {
        scope = 1;
        scopeCurator = 0;
        displayName = "Infantry phone cable endpoint";
        ace_dragging_canCarry = 0;
        ace_dragging_canDrag = 0;
        ace_cargo_canLoad = 0;
    };
};
class CfgFunctions {
    class fieldlink {
        tag = "fieldlink";
        class voice {
            FIELDLINK_REGISTER_FUNCTION(voice,preInit);
            FIELDLINK_REGISTER_FUNCTION(voice,postInit);
            FIELDLINK_REGISTER_FUNCTION(voice,changeLevel);
            FIELDLINK_REGISTER_FUNCTION(voice,volumeHUD);
            FIELDLINK_REGISTER_FUNCTION(voice,investigate);
            FIELDLINK_REGISTER_FUNCTION(voice,obstruction);
            FIELDLINK_REGISTER_FUNCTION(voice,obstructionWeight);
            FIELDLINK_REGISTER_FUNCTION(voice,enclosed);
            FIELDLINK_REGISTER_FUNCTION(voice,routeHints);

            FIELDLINK_REGISTER_FUNCTION(voice,vehicleProfile);
            FIELDLINK_REGISTER_FUNCTION(voice,intercomProfile);
            FIELDLINK_REGISTER_FUNCTION(voice,intercomServer);
            FIELDLINK_REGISTER_FUNCTION(voice,intercomClient);
            FIELDLINK_REGISTER_FUNCTION(voice,intercomInput);
            FIELDLINK_REGISTER_FUNCTION(voice,infantryPhoneEligible);
            FIELDLINK_REGISTER_FUNCTION(voice,infantryPhoneProfile);
            FIELDLINK_REGISTER_FUNCTION(voice,infantryPhoneServer);
            FIELDLINK_REGISTER_FUNCTION(voice,infantryPhoneClient);

            FIELDLINK_REGISTER_FUNCTION(voice,vehiclePath);
            FIELDLINK_REGISTER_FUNCTION(voice,updateOcclusion);
            FIELDLINK_REGISTER_FUNCTION(voice,requestSession);
            FIELDLINK_REGISTER_FUNCTION(voice,receiveSession);
            FIELDLINK_REGISTER_FUNCTION(voice,tick);
            FIELDLINK_REGISTER_FUNCTION(voice,lipTick);
            FIELDLINK_REGISTER_FUNCTION(voice,lipRequest);
            FIELDLINK_REGISTER_FUNCTION(voice,zeusClient);
            FIELDLINK_REGISTER_FUNCTION(voice,zeusRequest);
            FIELDLINK_REGISTER_FUNCTION(voice,zeusServer);
            FIELDLINK_REGISTER_FUNCTION(voice,communication);
            FIELDLINK_REGISTER_FUNCTION(voice,hearSpeech);
            FIELDLINK_REGISTER_FUNCTION(voice,hearAt);
            FIELDLINK_REGISTER_FUNCTION(voice,revealLocal);
            FIELDLINK_REGISTER_FUNCTION(voice,debugToggle);
            FIELDLINK_REGISTER_FUNCTION(voice,debugRequest);
            FIELDLINK_REGISTER_FUNCTION(voice,debugResponse);
            FIELDLINK_REGISTER_FUNCTION(voice,debugCleanup);
        };
    };
};
#include "volumeHUD.hpp"
class Extended_PreInit_EventHandlers {
    class FIELDLINK_ADDON(voice) {
        init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(voice,preInit));
    };
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(voice) {
        init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(voice,postInit));
    };
};
class CfgRemoteExec {
    class Functions {
        class FIELDLINK_FUNC(voice,infantryPhoneServer) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,requestSession) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,receiveSession) {allowedTargets = 1; jip = 0;};
        class FIELDLINK_FUNC(voice,zeusRequest) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,intercomServer) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,lipRequest) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,hearSpeech) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,revealLocal) {allowedTargets = 0; jip = 0;};
        class FIELDLINK_FUNC(voice,debugRequest) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(voice,debugResponse) {allowedTargets = 1; jip = 0;};
    };
};
