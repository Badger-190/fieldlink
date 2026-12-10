#include "script_component.hpp"
#include "categories.hpp"

class CfgPatches {
    class FIELDLINK_MAIN_ADDON {
        name = FIELDLINK_ADDON_NAME(Main);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"A3_Data_F"};
        units[] = {};
        weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
        version = FIELDLINK_VERSION_TEXT;
    };
};

class CfgFunctions {class fieldlink {class main {
    FIELDLINK_REGISTER_FUNCTION(main,panelDrag);
};};};
