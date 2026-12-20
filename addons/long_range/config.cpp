#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(long_range) {
        name = FIELDLINK_ADDON_NAME(Long Range Radios);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_radios","fieldlink_short_range","cba_common","A3_Weapons_F_Items"};
        units[] = {"fieldlink_radio_lr_station"}; weapons[] = {FIELDLINK_LR_BASE};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class fieldlink_radio_lr: CBA_MiscItem {
        scope = 2; scopeArsenal = 2;
        displayName = "Fieldlink Long Range Radio";
        descriptionShort = "Carryable long-range radio. Nominal clear-terrain range: 20 km. Select using the radio selector in Ctrl+P.";
        author = FIELDLINK_AUTHOR;
        model = FIELDLINK_QPATH(long_range,data\fieldlink_lr20.p3d);
        picture = FIELDLINK_QPATH(short_range,ui\radio_152.paa);
        FIELDLINK_VAR(radios,item) = 1;
        FIELDLINK_VAR(radios,base) = FIELDLINK_LR_BASE;
        ace_arsenal_uniqueBase = FIELDLINK_LR_BASE;
        FIELDLINK_VAR(radios,range) = FIELDLINK_LR_RANGE;
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 40;};
    };
    #include "instances.hpp"
};
class CfgFunctions {
    class fieldlink {
        class long_range {
            FIELDLINK_REGISTER_FUNCTION(long_range,enableBackpack);
            FIELDLINK_REGISTER_FUNCTION(long_range,init);
            FIELDLINK_REGISTER_FUNCTION(long_range,load);
        };
    };
};

class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(long_range) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(long_range,init));};
};

class CfgVehicles {
 class fieldlink_radio_station;
 class fieldlink_radio_lr_station: fieldlink_radio_station {
  scope = 2;scopeCurator = 2;displayName = "Fieldlink LR-20 (Handset Station)";
  model = FIELDLINK_QPATH(long_range,data\fieldlink_lr20.p3d);
  fieldlink_radioClass = "fieldlink_radio_lr";

 };
};
