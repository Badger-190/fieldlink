#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(compat_ace) {
        name = FIELDLINK_ADDON_NAME(Optional ACE Support);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_radios","cba_loadout"};
        units[] = {}; weapons[] = {};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgFunctions {
    class fieldlink {
        class compat_ace {
            FIELDLINK_REGISTER_FUNCTION(compat_ace,init);
            FIELDLINK_REGISTER_FUNCTION(compat_ace,loadoutHooks);
            FIELDLINK_REGISTER_FUNCTION(compat_ace,profile);
        };
    };
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(compat_ace) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(compat_ace,init));};
};

class Cfg3DEN {
    class EventHandlers {
        class fieldlink_loadoutHooks {
            onMissionNew = "[] call fieldlink_fnc_compat_ace_loadoutHooks";
            onMissionLoad = "[] call fieldlink_fnc_compat_ace_loadoutHooks";
        };
    };
};
