#include "script_component.hpp"
#include "categories.hpp"

class CfgPatches {
    class FIELDLINK_MAIN_ADDON {
        name = FIELDLINK_ADDON_NAME(Main);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"A3_Data_F","cba_settings","cba_xeh"};
        units[] = {};
        weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
        version = FIELDLINK_VERSION_TEXT;
    };
};

class CfgFunctions {class fieldlink {class main {
    FIELDLINK_REGISTER_FUNCTION(main,preInit);
    FIELDLINK_REGISTER_FUNCTION(main,compatibilityMatch);
    class main_compatibilityCheck {file = FIELDLINK_QPATH(main,functions\fnc_compatibilityCheck.sqf); preStart = 1;};
    class main_compatibilityNotice {file = FIELDLINK_QPATH(main,functions\fnc_compatibilityNotice.sqf); postInit = 1;};
    FIELDLINK_REGISTER_FUNCTION(main,theme);
    FIELDLINK_REGISTER_FUNCTION(main,uiProvider);
    FIELDLINK_REGISTER_FUNCTION(main,uiSurface);
    FIELDLINK_REGISTER_FUNCTION(main,uiMessage);
    FIELDLINK_REGISTER_FUNCTION(main,uiEvent);
    FIELDLINK_REGISTER_FUNCTION(main,deviceItem);
    FIELDLINK_REGISTER_FUNCTION(main,empDisabled);
    FIELDLINK_REGISTER_FUNCTION(main,equipmentClass);
    FIELDLINK_REGISTER_FUNCTION(main,uiDocumentWatch);
    FIELDLINK_REGISTER_FUNCTION(main,rptLog);
    FIELDLINK_REGISTER_FUNCTION(main,timing);
    FIELDLINK_REGISTER_FUNCTION(main,frameTiming);
    FIELDLINK_REGISTER_FUNCTION(main,panelDrag);
    FIELDLINK_REGISTER_FUNCTION(main,storageFile);
    FIELDLINK_REGISTER_FUNCTION(main,storageNamespace);
    FIELDLINK_REGISTER_FUNCTION(main,storageFlush);
};};};

class Extended_PreInit_EventHandlers {
    class FIELDLINK_MAIN_ADDON {init = FIELDLINK_STRINGIFY([] call FIELDLINK_FUNC(main,preInit));};
};

// External addons register unique classes here, apiVersion = 1.
class CfgFieldlinkThemes {};

class CfgFieldlinkUIProviders {};
