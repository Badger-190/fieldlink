#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(radios) {
        name = FIELDLINK_ADDON_NAME(Radios);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main","fieldlink_voice","A3_UI_F","A3_Modules_F","cba_common","cba_settings","cba_xeh","A3_Props_F_Enoch_Military_Equipment"};
        units[] = {"fieldlink_radioNetPlanModule","fieldlink_radioPresetsZeus"}; weapons[] = {FIELDLINK_BOOSTER_ITEM};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class fieldlink_booster_antenna: CBA_MiscItem {
        scope = 2; scopeArsenal = 2;
        author = FIELDLINK_AUTHOR;
        displayName = "Fieldlink Booster Antenna";
        descriptionShort = "Deploy to double carried radio range within 50 m. Does not stack, relay traffic, or affect vehicle radios.";
        model = "\a3\Props_F_Enoch\Military\Equipment\OmniDirectionalAntenna_01_F.p3d";
        hiddenSelections[] = {"Camo_1"};
        hiddenSelectionsTextures[] = {"\a3\Props_F_Enoch\Military\Equipment\data\OmniDirectionalAntenna_01_Black_CO.paa"};
        picture = "\A3\Weapons_F\Data\UI\gear_item_radio_ca.paa";
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 40;};
    };
};
class CfgFunctions {
    class fieldlink {
        class radios {
            FIELDLINK_REGISTER_FUNCTION(radios,preInit);
            FIELDLINK_REGISTER_FUNCTION(radios,init);
            FIELDLINK_REGISTER_FUNCTION(radios,presetValidate);
            FIELDLINK_REGISTER_FUNCTION(radios,presetState);
            FIELDLINK_REGISTER_FUNCTION(radios,presetList);
            FIELDLINK_REGISTER_FUNCTION(radios,presetModule);
            FIELDLINK_REGISTER_FUNCTION(radios,presetServer);
            FIELDLINK_REGISTER_FUNCTION(radios,presetResponse);
            FIELDLINK_REGISTER_FUNCTION(radios,presetWatch);
            FIELDLINK_REGISTER_FUNCTION(radios,presetEden);
            FIELDLINK_REGISTER_FUNCTION(radios,presetEditor);
            FIELDLINK_REGISTER_FUNCTION(radios,programmer);

            FIELDLINK_REGISTER_FUNCTION(radios,boosterRequest);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterPlacement);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterPlacementTick);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterSurface);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterSnap);

            FIELDLINK_REGISTER_FUNCTION(radios,boosterServer);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterAvailable);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterActions);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterNotice);
            FIELDLINK_REGISTER_FUNCTION(radios,boosterFactor);

            FIELDLINK_REGISTER_FUNCTION(radios,inventory);
            FIELDLINK_REGISTER_FUNCTION(radios,base);
            FIELDLINK_REGISTER_FUNCTION(radios,name);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleRadio);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleStation);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleTick);
            FIELDLINK_REGISTER_FUNCTION(radios,request);
            FIELDLINK_REGISTER_FUNCTION(radios,server);
            FIELDLINK_REGISTER_FUNCTION(radios,response);
            FIELDLINK_REGISTER_FUNCTION(radios,tick);
            FIELDLINK_REGISTER_FUNCTION(radios,uiTick);
            FIELDLINK_REGISTER_FUNCTION(radios,channel);
            FIELDLINK_REGISTER_FUNCTION(radios,input);
            FIELDLINK_REGISTER_FUNCTION(radios,formatChannel);
            FIELDLINK_REGISTER_FUNCTION(radios,debugToggle);
            FIELDLINK_REGISTER_FUNCTION(radios,debugRequest);
            FIELDLINK_REGISTER_FUNCTION(radios,spawn);
            FIELDLINK_REGISTER_FUNCTION(radios,locations);
            FIELDLINK_REGISTER_FUNCTION(radios,snapshot);
            FIELDLINK_REGISTER_FUNCTION(radios,normalizeLoadout);
            FIELDLINK_REGISTER_FUNCTION(radios,restore);
            FIELDLINK_REGISTER_FUNCTION(radios,restoreTick);
            FIELDLINK_REGISTER_FUNCTION(radios,propagation);
            FIELDLINK_REGISTER_FUNCTION(radios,towerScan);
            FIELDLINK_REGISTER_FUNCTION(radios,towerTick);
            FIELDLINK_REGISTER_FUNCTION(radios,towerMarkers);
            FIELDLINK_REGISTER_FUNCTION(radios,pathLoss);
            FIELDLINK_REGISTER_FUNCTION(radios,range);
            FIELDLINK_REGISTER_FUNCTION(radios,toggleCode);
            FIELDLINK_REGISTER_FUNCTION(radios,maxChannel);
            FIELDLINK_REGISTER_FUNCTION(radios,defaults);
        };
    };
};
class Extended_PreInit_EventHandlers {
    class FIELDLINK_ADDON(radios) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(radios,preInit));};
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(radios) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(radios,init));};
};
class CfgRemoteExec {
    class Functions {
        class FIELDLINK_FUNC(radios,boosterServer) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(radios,boosterNotice) {allowedTargets = 1; jip = 0;};
        class FIELDLINK_FUNC(radios,server) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(radios,debugRequest) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(radios,response) {allowedTargets = 1; jip = 0;};
        class FIELDLINK_FUNC(radios,presetResponse) {allowedTargets = 1; jip = 0;};
    };
};

// Clickable LCD text, with no inherited button shadow or pressed offset.
class RscButton;
class FIELDLINK_VAR(radios,screenButton): RscButton {
    font = "EtelkaMonospacePro";
    shadow = 0;
    style = 2;
    borderSize = 0;
    offsetX = 0; offsetY = 0;
    offsetPressedX = 0; offsetPressedY = 0;
    colorText[] = {0.06,0.12,0,1};
    colorBackground[] = {0,0,0,0};
    colorBackgroundActive[] = {0,0,0,0};
    colorBackgroundDisabled[] = {0,0,0,0};
    colorFocused[] = {0,0,0,0};
    colorShadow[] = {0,0,0,0};
};

class CfgVehicles {
 class Logic;
 class Module_F: Logic {class AttributesBase {class Edit;class Combo;};class ModuleDescription;};
 class fieldlink_radioNetPlanModule: Module_F {
  scope = 2;scopeCurator = 0;displayName = "Radio Net Plan";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_radios_presetModule";isGlobal = 0;isTriggerActivated = 0;isDisposable = 1;
  class Attributes: AttributesBase {
   class Channels: Edit {
    property = "fieldlink_netPlan_channels";displayName = "Radio channels";control = "fieldlink_netPlanAttribute";
    typeName = "STRING";defaultValue = "'[]'";expression = "_this setVariable ['Channels',_value];";
    tooltip = "Ten starting rows. Add more as needed, up to 128 mission entries. Name, frequency and optional code. Radio type follows frequency.";
   };
   class Audience: Combo {
    property = "fieldlink_netPlan_audience";displayName = "Available to";typeName = "NUMBER";defaultValue = "0";expression = "_this setVariable ['Audience',_value];";
    class Values {
     class All {name = "Everyone";value = 0;};class West {name = "BLUFOR";value = 1;};class East {name = "OPFOR";value = 2;};class Independent {name = "Independent";value = 3;};class Civilian {name = "Civilian";value = 4;};
    };
   };
  };
  class ModuleDescription: ModuleDescription {description = "Mission radio presets. No synchronization needed. Radios display only compatible entries. Zeus can edit the running plan with Configure Radio Presets.";};
 };
 class fieldlink_radioPresetsZeus: Module_F {
  scope = 1;scopeCurator = 2;displayName = "Configure Radio Presets";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
  function = "";curatorInfoType = "";isGlobal = 1;isTriggerActivated = 0;isDisposable = 1;
 };
};
class Cfg3DEN {class Attributes {class Edit;class fieldlink_netPlanAttribute: Edit {
 attributeLoad = "['attributeLoad',_this,_value] call fieldlink_fnc_radios_presetEden";
 attributeSave = "['attributeSave',_this] call fieldlink_fnc_radios_presetEden";
};};};
class fieldlink_presetEdenDialog {idd = 17800;movingEnable = 0;enableSimulation = 1;onLoad = "['load',_this select 0] call fieldlink_fnc_radios_presetEden";class controls {};};
class fieldlink_presetDialog {idd = 17700;movingEnable = 0;enableSimulation = 1;onLoad = "['load',_this select 0] call fieldlink_fnc_radios_presetEditor";class controls {};};

class fieldlink_radios_programmerButton: RscButton {
 font = "RobotoCondensedBold";shadow = 0;style = 2;borderSize = 0;
 offsetX = 0;offsetY = 0;offsetPressedX = 0;offsetPressedY = 0;
 colorText[] = {.94,.91,.8,1};colorBackground[] = {.19,.20,.14,1};
 colorBackgroundActive[] = {.32,.30,.19,1};colorFocused[] = {.25,.25,.17,1};
 colorBackgroundDisabled[] = {.09,.10,.08,1};colorDisabled[] = {.45,.45,.40,1};colorShadow[] = {0,0,0,0};
};
