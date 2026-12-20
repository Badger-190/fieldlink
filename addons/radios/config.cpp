#include "script_component.hpp"
class CfgPatches {
    class FIELDLINK_ADDON(radios) {
        name = FIELDLINK_ADDON_NAME(Radios);
        author = FIELDLINK_AUTHOR;
        requiredVersion = FIELDLINK_REQUIRED_VERSION;
        requiredAddons[] = {"fieldlink_main","fieldlink_voice","A3_UI_F","A3_Modules_F","A3_Structures_F","cba_common","cba_settings","cba_xeh","A3_Props_F_Enoch_Military_Equipment"};
        units[] = {"fieldlink_radioNetPlanModule","fieldlink_radioPresetsZeus","fieldlink_worldRadioZeus"}; weapons[] = {FIELDLINK_BOOSTER_ITEM,"fieldlink_radio_programmer"};
        versionAr[] = {FIELDLINK_VERSION_ARRAY};
    };
};
class CfgWeapons {
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class fieldlink_radio_programmer: CBA_MiscItem {
        scope = 1; scopeArsenal = 0;
        displayName = "Fieldlink Radio Programmer";
        fieldlink_deviceType = "Programmer";
        model = "\A3\Weapons_F\Items\GPS";
        picture = "\A3\Weapons_F\Data\UI\gear_item_gps_ca.paa";
        class ItemInfo: CBA_MiscItem_ItemInfo {mass = 4;};
    };
    class fieldlink_booster_antenna: CBA_MiscItem {
        fieldlink_deviceType = "Booster";
        fieldlink_booster_object = FIELDLINK_BOOSTER_OBJECT;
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
            FIELDLINK_REGISTER_FUNCTION(radios,worldProfile);
            FIELDLINK_REGISTER_FUNCTION(radios,worldNetRows);
            FIELDLINK_REGISTER_FUNCTION(radios,worldEden);
            FIELDLINK_REGISTER_FUNCTION(radios,worldConfigure);
            FIELDLINK_REGISTER_FUNCTION(radios,worldTick);
            FIELDLINK_REGISTER_FUNCTION(radios,worldRegister);
            FIELDLINK_REGISTER_FUNCTION(radios,worldDiscover);
            FIELDLINK_REGISTER_FUNCTION(radios,handsetServer);
            FIELDLINK_REGISTER_FUNCTION(radios,handsetActions);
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
            FIELDLINK_REGISTER_FUNCTION(radios,channels);
            FIELDLINK_REGISTER_FUNCTION(radios,channelPage);
            FIELDLINK_REGISTER_FUNCTION(radios,scanServer);
            FIELDLINK_REGISTER_FUNCTION(radios,scanTick);
            FIELDLINK_REGISTER_FUNCTION(radios,channelKeys);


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
            FIELDLINK_REGISTER_FUNCTION(radios,allocate);
            FIELDLINK_REGISTER_FUNCTION(radios,assignmentApply);
            FIELDLINK_REGISTER_FUNCTION(radios,base);
            FIELDLINK_REGISTER_FUNCTION(radios,family);
            FIELDLINK_REGISTER_FUNCTION(radios,isPrototype);
            FIELDLINK_REGISTER_FUNCTION(radios,name);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleRadio);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleStation);
            FIELDLINK_REGISTER_FUNCTION(radios,vehicleTick);
            FIELDLINK_REGISTER_FUNCTION(radios,request);
            FIELDLINK_REGISTER_FUNCTION(radios,server);
            FIELDLINK_REGISTER_FUNCTION(radios,response);
            FIELDLINK_REGISTER_FUNCTION(radios,tick);
            FIELDLINK_REGISTER_FUNCTION(radios,ptt);
            FIELDLINK_REGISTER_FUNCTION(radios,pttBlocked);
            FIELDLINK_REGISTER_FUNCTION(radios,arsenalActive);
            FIELDLINK_REGISTER_FUNCTION(radios,pttKeyMatch);
            FIELDLINK_REGISTER_FUNCTION(radios,pttUi);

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
            FIELDLINK_REGISTER_FUNCTION(radios,pathSpectrum);
            FIELDLINK_REGISTER_FUNCTION(radios,antennaEnvironment);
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
class Extended_Init_EventHandlers {
 class fieldlink_radio_station {
  class fieldlink_radios_station {init = "_this call fieldlink_fnc_radios_worldRegister";};
 };
};
class Extended_PostInit_EventHandlers {
    class FIELDLINK_ADDON(radios) {init = FIELDLINK_STRINGIFY(call FIELDLINK_FUNC(radios,init));};
};
class CfgRemoteExec {
    class Functions {
        class FIELDLINK_FUNC(radios,boosterServer) {allowedTargets = 2; jip = 0;};
        class FIELDLINK_FUNC(radios,boosterNotice) {allowedTargets = 1; jip = 0;};
        class FIELDLINK_FUNC(radios,handsetServer) {allowedTargets = 2; jip = 0;};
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
 // Use the same established prop base as Fieldlink speakers and beacons.
 // A forward declaration must not create or reopen an incomplete engine class.
 class House_F;
 class fieldlink_radio_station: House_F {
  scope = 0; scopeCurator = 0; displayName = "Fieldlink Radio Station";
  editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY); editorSubcategory = "fieldlink_equipment";
  vehicleClass = "Small_items"; simulation = "house"; armor = 10; destrType = "DestructNo";
  class Attributes {
   class fieldlink_worldPlan {property = "fieldlink_worldPlan";displayName = "Fixed radio programming";tooltip = "Set PRI/ADD, default channel and monitored channels. Speakers start enabled; handset programming is locked.";control = "fieldlink_worldRadioAttribute";typeName = "STRING";defaultValue = "'[]'";expression = "_this setVariable ['fieldlink_worldPlan',_value];";};
  };
 };
 class Logic;
 class Module_F: Logic {class AttributesBase {class Edit;class Combo;};class ModuleDescription;};
 class fieldlink_radioNetPlanModule: Module_F {
  scope = 2;scopeCurator = 0;displayName = "Radio Net Plan";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_radios_presetModule";isGlobal = 0;isTriggerActivated = 0;isDisposable = 1;
  class Attributes: AttributesBase {
   class Channels: Edit {
    property = "fieldlink_netPlan_channels";displayName = "Radio channels";control = "fieldlink_netPlanAttribute";
    typeName = "STRING";defaultValue = "'[]'";expression = "_this setVariable ['Channels',_value];";
    tooltip = "Ten starting rows, expandable to 128. Leave ADD blank for a frequency preset, or enter PRI and ADD to create a paired channel. Both frequencies must belong to the same SR/LR band.";
   };
   class Audience: Combo {
    property = "fieldlink_netPlan_audience";displayName = "Available to";typeName = "NUMBER";defaultValue = "0";expression = "_this setVariable ['Audience',_value];";
    class Values {
     class All {name = "Everyone";value = 0;};class West {name = "BLUFOR";value = 1;};class East {name = "OPFOR";value = 2;};class Independent {name = "Independent";value = 3;};class Civilian {name = "Civilian";value = 4;};
    };
   };
  };
  class ModuleDescription: ModuleDescription {description = "Radio Net Plan for fixed and placed radios. No synchronization needed. Carried-radio programmers use personal channels. Zeus can edit the running plan with Configure Radio Presets.";};
 };
 class fieldlink_worldRadioZeus: Module_F {
  scope = 1;scopeCurator = 2;displayName = "Configure Placed Radio";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
  function = "";curatorInfoType = "";curatorCanAttach = 1;isGlobal = 1;isTriggerActivated = 0;isDisposable = 1;
 };
 class fieldlink_radioPresetsZeus: Module_F {
  scope = 1;scopeCurator = 2;displayName = "Configure Radio Presets";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
  function = "";curatorInfoType = "";isGlobal = 1;isTriggerActivated = 0;isDisposable = 1;
 };
};
class Cfg3DEN {class Attributes {class Edit;class fieldlink_worldRadioAttribute: Edit {attributeLoad = "['attributeLoad',_this,_value] call fieldlink_fnc_radios_worldEden";attributeSave = "['attributeSave',_this] call fieldlink_fnc_radios_worldEden";};class fieldlink_netPlanAttribute: Edit {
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

class fieldlink_worldRadioDialog {idd = 17810;movingEnable = 0;enableSimulation = 1;onLoad = "['load',_this select 0] call fieldlink_fnc_radios_worldEden";class controls {};};
