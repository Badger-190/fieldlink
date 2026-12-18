#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(short_range) {
        name = FIELDLINK_ADDON_NAME(Short Range Radios);
        author = FIELDLINK_AUTHOR; requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_radios","A3_Weapons_F","A3_UI_F"};
        units[] = {"fieldlink_radio_152_station"}; weapons[] = {FIELDLINK_RADIO_BASE};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class ItemRadio;
    class fieldlink_radio_152: ItemRadio {
        scope = 2; scopeArsenal = 2;
        displayName = "Fieldlink 152";
        model = FIELDLINK_QPATH(short_range,data\fieldlink_152.p3d);
        descriptionShort = "Fieldlink handheld radio. Primary and additional channels. Nominal range: 5 km.";
        author = FIELDLINK_AUTHOR;
        FIELDLINK_VAR(radios,item) = 1;
        FIELDLINK_VAR(radios,base) = FIELDLINK_RADIO_BASE;
        ace_arsenal_uniqueBase = FIELDLINK_RADIO_BASE;
        FIELDLINK_VAR(radios,range) = 5000;
        picture = FIELDLINK_QPATH(short_range,ui\radio_152.paa);
    };
    #include "instances.hpp"
};
class CfgFunctions {
    class fieldlink {
        class short_range {
            FIELDLINK_REGISTER_FUNCTION(short_range,init);
            FIELDLINK_REGISTER_FUNCTION(short_range,open);
            FIELDLINK_REGISTER_FUNCTION(short_range,load);
            FIELDLINK_REGISTER_FUNCTION(short_range,action);
            FIELDLINK_REGISTER_FUNCTION(short_range,render);
        };
    };
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(short_range) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(short_range,init));};
};
class RscButton;
class FIELDLINK_VAR(short_range,button): RscButton {
    colorText[] = {0,0,0,0};
    colorBackground[] = {0,0,0,0};
    colorBackgroundActive[] = {0.1,0.2,0,0.15};
    colorBackgroundDisabled[] = {0,0,0,0};
    colorFocused[] = {0,0,0,0};
    colorShadow[] = {0,0,0,0};
    borderSize = 0;
};
class FIELDLINK_VAR(short_range,dialog) {
    idd = FIELDLINK_RADIO_IDD;
    movingEnable = 0; enableSimulation = 1;
    onLoad = FIELDLINK_STRINGIFY(_this call FIELDLINK_FUNC(short_range,load));
    class controls {};
};

class CfgVehicles {
 class fieldlink_radio_station;
 class fieldlink_radio_152_station: fieldlink_radio_station {
  scope = 2;scopeCurator = 2;displayName = "Fieldlink 152 (Handset Station)";
  model = FIELDLINK_QPATH(short_range,data\fieldlink_152.p3d);
  fieldlink_radioClass = "fieldlink_radio_152";

 };
};
