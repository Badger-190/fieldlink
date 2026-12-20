#include "script_component.hpp"
class CfgPatches {
 class fieldlink_jamming {
  name = "Fieldlink - Jamming"; author = FIELDLINK_AUTHOR; requiredVersion = FIELDLINK_REQUIRED_VERSION;
  requiredAddons[] = {"fieldlink_radios","A3_Props_F_Exp_A_Military_Equipment","A3_UI_F","cba_common","A3_Modules_F","cba_settings"};
  units[] = {"fieldlink_jammer","fieldlink_jammerModule","fieldlink_jammerZeus","fieldlink_towerHackModule","fieldlink_communicationIntelModule","fieldlink_hackingEventModule","fieldlink_towerToggleZeus","fieldlink_intelZeus"}; weapons[] = {"fieldlink_signal_detector"}; versionAr[] = {FIELDLINK_VERSION_ARRAY};
 };
};
class CfgVehicles {
 class Logic;
 class Module_F: Logic {
  class AttributesBase {class Edit; class Checkbox; class Combo;};
  class ModuleDescription;
 };
 class fieldlink_jammerModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "Configure Jammer";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_jamming_module"; functionPriority = 1;
  isGlobal = 0; isTriggerActivated = 0; isDisposable = 1; is3DEN = 0;
  class Attributes: AttributesBase {
   class OwnerSide: Combo {
    property = "fieldlink_jammerModule_OwnerSide"; displayName = "Friendly access";
    tooltip = "Everyone else must hack. No friendly side locks controls for all ordinary players.";
    typeName = "NUMBER"; defaultValue = "-1"; expression = "_this setVariable ['OwnerSide',_value];";
    class Values {
     class None {name = "No friendly side"; value = -1;};
     class West {name = "BLUFOR and allies"; value = 0;};
     class East {name = "OPFOR and allies"; value = 1;};
     class Independent {name = "Independent and allies"; value = 2;};
     class Civilian {name = "Civilian and allies"; value = 3;};
    };
   };

   class Range: Edit {
    property = "fieldlink_jammerModule_Range"; displayName = "Range (km)"; tooltip = "0.5 to 10 omni, or 0.5 to 20 directional.";
    typeName = "NUMBER"; defaultValue = "5"; expression = "_this setVariable ['Range',_value];";
   };
   class Bearing: Edit {
    property = "fieldlink_jammerModule_Bearing"; displayName = "Direction (degrees)"; tooltip = "0 north, 90 east, 180 south, 270 west.";
    typeName = "NUMBER"; defaultValue = "0"; expression = "_this setVariable ['Bearing',_value];";
   };
   class Low: Edit {
    property = "fieldlink_jammerModule_Low"; displayName = "Channel from"; tooltip = "30 to 512, in steps of 0.1.";
    typeName = "NUMBER"; defaultValue = "30"; expression = "_this setVariable ['Low',_value];";
   };
   class High: Edit {
    property = "fieldlink_jammerModule_High"; displayName = "Channel to"; tooltip = "30 to 512, in steps of 0.1. Long range 30-99.9; short range 100-512.";
    typeName = "NUMBER"; defaultValue = "512"; expression = "_this setVariable ['High',_value];";
   };
   class Directional: Checkbox {
    property = "fieldlink_jammerModule_Directional"; displayName = "Directional mode";
    tooltip = "Unchecked: omnidirectional. Checked: directional cone at the selected bearing.";
    typeName = "BOOL"; defaultValue = "false"; expression = "_this setVariable ['Directional',_value];";
   };
   class AutoStart: Checkbox {
    property = "fieldlink_jammerModule_AutoStart"; displayName = "Automatic activation";
    tooltip = "Start at mission launch, or wait for any synchronized trigger. Uncheck to configure only. Uses 30-second warm-up.";
    typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['AutoStart',_value];";
   };
  };
  class ModuleDescription: ModuleDescription {
   description = "Sync this module to Fieldlink jammer crates or vehicles. No trigger: start at mission launch. Sync a trigger to wait for its activation; deactivation stops jamming. Sync one configuration module per crate. Destroyed crates cannot restart.";
   sync[] = {"fieldlink_jammer","LandVehicle","Air","Ship","EmptyDetector"};
  };
 };

 class fieldlink_jammerZeus: Module_F {
  scope = 1; scopeCurator = 2; displayName = "Place / Configure Jammer";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  curatorCanAttach = 1; function = ""; curatorInfoType = "";
  isGlobal = 1; isTriggerActivated = 0; isDisposable = 1;
 };

 class fieldlink_towerHackModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "Hackable Relay Tower";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_jamming_objectiveModule"; isGlobal = 0; isTriggerActivated = 0; isDisposable = 1;
  class Attributes: AttributesBase {
   class RecoveryMinutes: Edit {
    property = "fieldlink_tower_Recovery"; displayName = "Recovery time (minutes)";
    tooltip = "5 to 120 minutes. Opposing sides may restore early by hacking.";
    typeName = "NUMBER"; defaultValue = "10"; expression = "_this setVariable ['RecoveryMinutes',_value];";
   };
   class Permanent: Checkbox {
    property = "fieldlink_tower_Permanent"; displayName = "Disable for rest of mission";
    tooltip = "No player restoration or automatic recovery. Zeus and mission scripts may override.";
    typeName = "BOOL"; defaultValue = "false"; expression = "_this setVariable ['Permanent',_value];";
   };
  };
  class ModuleDescription: ModuleDescription {
   description = "Automatically binds the closest eligible relay tower within 100 m. Place near its base. Only designated towers can be hacked. Sync Hacking Event to this module, not the terrain tower.";
   sync[] = {"fieldlink_hackingEventModule"};
  };
 };
 class fieldlink_communicationIntelModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "Communication Intel";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_jamming_objectiveModule"; isGlobal = 0; isTriggerActivated = 0; isDisposable = 1;
  class Attributes: AttributesBase {
   class Title: Edit {
    property = "fieldlink_intel_Title"; displayName = "Intel title";
    typeName = "STRING"; defaultValue = "'Communication Intel'"; expression = "_this setVariable ['Title',_value];";
   };
   class Contents: Edit {
    property = "fieldlink_intel_Contents"; displayName = "Intel contents";
    tooltip = "Diary text. Use <br/> for line breaks. Unlocked for the hacker's entire side.";
    typeName = "STRING"; defaultValue = "''"; expression = "_this setVariable ['Contents',_value];";
   };
   class Audio: Edit {
    property = "fieldlink_intel_Audio"; displayName = "Audio recording";
    control = "fieldlink_intel_audio"; typeName = "STRING"; defaultValue = "''";
    tooltip = "Mission OGG, WAV or WSS. This selector also saves the mission audio catalogue for Zeus. Reopen after adding files.";
    expression = "_this setVariable ['Audio',_value];";
   };
  };
  class ModuleDescription: ModuleDescription {
   description = "Sync directly to physical objects to make them stationary hackable intel sources, or sync to a Hacking Event module to award this record on its event. Includes late joiners and respawns.";
   sync[] = {"fieldlink_hackingEventModule","AnyThing"};
  };
 };
 class fieldlink_hackingEventModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "Hacking Event";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_jamming_objectiveModule"; isGlobal = 0; isTriggerActivated = 0; isDisposable = 1;
  class Attributes: AttributesBase {
   class Event: Combo {
    property = "fieldlink_hacking_Event"; displayName = "Watch event";
    typeName = "STRING"; defaultValue = "'success'"; expression = "_this setVariable ['Event',_value];";
    class Values {
     class Success {name = "Hack succeeded"; value = "success";};
     class Failure {name = "Hack failed (timeout / mistake)"; value = "failure";};
     class Cancel {name = "Hack cancelled / interrupted"; value = "cancel";};
     class Disabled {name = "Tower disabled"; value = "disabled";};
     class Restored {name = "Tower restored"; value = "restored";};
    };
   };
  };
  class ModuleDescription: ModuleDescription {
   description = "Sync to a jammer/object, Configure Jammer or Hackable Relay Tower module. Sync triggers and Communication Intel modules as outputs. Owns trigger condition, preserves activation/deactivation code and repeat setting. Use Server Only triggers for mission logic.";
   sync[] = {"AnyVehicle","fieldlink_jammerModule","fieldlink_towerHackModule","fieldlink_communicationIntelModule","EmptyDetector"};
  };
 };
 class fieldlink_towerToggleZeus: Module_F {
  scope = 1; scopeCurator = 2; displayName = "Tower Toggle";
  category = "fieldlink_modules"; author = FIELDLINK_AUTHOR; curatorCanAttach = 1;
  function = ""; curatorInfoType = ""; isGlobal = 1; isTriggerActivated = 0; isDisposable = 1;
 };
 class fieldlink_intelZeus: fieldlink_towerToggleZeus {displayName = "Attach Communication Intel";};

 class Land_DataTerminal_01_F;
 class fieldlink_jammer: Land_DataTerminal_01_F {
  fieldlink_jamming_terminalAnimation = 1;
  scope = 2; scopeCurator = 2; displayName = "Fieldlink Jammer"; author = FIELDLINK_AUTHOR;
  editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY);
  ace_cargo_size = 4; ace_cargo_canLoad = 0; ace_dragging_canDrag = 0; ace_dragging_canCarry = 0;
  armor = 30; armorStructural = 1; destrType = "DestructBuilding";
  transportMaxBackpacks = 0; transportMaxMagazines = 0; transportMaxWeapons = 0;
 };
};
class CfgWeapons {
 class CBA_MiscItem; class CBA_MiscItem_ItemInfo;
 class fieldlink_signal_detector: CBA_MiscItem {
        fieldlink_deviceType = "SignalTool";
  scope = 2; scopeArsenal = 2; displayName = "Fieldlink Signal Tool";
  descriptionShort = "Tracks jammers and hacks designated communications equipment with configurable minigames.";
  model = "\a3\Weapons_F\Ammo\mag_minedetector.p3d";
  picture = "\A3\Weapons_F\Items\data\UI\gear_MineDetector_CA.paa";
  class ItemInfo: CBA_MiscItem_ItemInfo {mass = 20;};
 };
};
class CfgFunctions {class fieldlink {class jamming {
 FIELDLINK_REGISTER_FUNCTION(jamming,init);
 FIELDLINK_REGISTER_FUNCTION(jamming,propagation);
 FIELDLINK_REGISTER_FUNCTION(jamming,move);
 FIELDLINK_REGISTER_FUNCTION(jamming,moveServer);
 FIELDLINK_REGISTER_FUNCTION(jamming,moveTick);
 FIELDLINK_REGISTER_FUNCTION(jamming,moveFinish);
 FIELDLINK_REGISTER_FUNCTION(jamming,moveSnap);

 FIELDLINK_REGISTER_FUNCTION(jamming,hackGoal);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackEligible);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackTargets);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackLabel);
 FIELDLINK_REGISTER_FUNCTION(jamming,findTower);
 FIELDLINK_REGISTER_FUNCTION(jamming,towerSet);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackEvent);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelRegister);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelProtect);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelProtectTick);
 FIELDLINK_REGISTER_FUNCTION(jamming,objectiveModule);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelAward);
 FIELDLINK_REGISTER_FUNCTION(jamming,objectiveServer);
 FIELDLINK_REGISTER_FUNCTION(jamming,objectiveTick);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelEditor);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelSave);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelAudio);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelAudioServer);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelFiles);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelFileValid);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelModuleAudio);
 FIELDLINK_REGISTER_FUNCTION(jamming,intelAttribute);

 FIELDLINK_REGISTER_FUNCTION(jamming,gameCreate);
 FIELDLINK_REGISTER_FUNCTION(jamming,gameStep);
 FIELDLINK_REGISTER_FUNCTION(jamming,timingPosition);
 FIELDLINK_REGISTER_FUNCTION(jamming,gameDraw);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackFinish);

 FIELDLINK_REGISTER_FUNCTION(jamming,near);
 FIELDLINK_REGISTER_FUNCTION(jamming,access);
 FIELDLINK_REGISTER_FUNCTION(jamming,animate);
 FIELDLINK_REGISTER_FUNCTION(jamming,zeusDispatch);
 FIELDLINK_REGISTER_FUNCTION(jamming,zeusWatch);
 FIELDLINK_REGISTER_FUNCTION(jamming,rotate);
 FIELDLINK_REGISTER_FUNCTION(jamming,connected);
 FIELDLINK_REGISTER_FUNCTION(jamming,puzzle);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackServer);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackTick);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackAction);
 FIELDLINK_REGISTER_FUNCTION(jamming,hackDraw);
 FIELDLINK_REGISTER_FUNCTION(jamming,preInit);

 FIELDLINK_REGISTER_FUNCTION(jamming,register);
 FIELDLINK_REGISTER_FUNCTION(jamming,syncDisplay);
 FIELDLINK_REGISTER_FUNCTION(jamming,module);
 FIELDLINK_REGISTER_FUNCTION(jamming,tick);
 FIELDLINK_REGISTER_FUNCTION(jamming,request);
 FIELDLINK_REGISTER_FUNCTION(jamming,server);
 FIELDLINK_REGISTER_FUNCTION(jamming,response);
 FIELDLINK_REGISTER_FUNCTION(jamming,open);
 FIELDLINK_REGISTER_FUNCTION(jamming,load);
 FIELDLINK_REGISTER_FUNCTION(jamming,action);
 FIELDLINK_REGISTER_FUNCTION(jamming,map);
 FIELDLINK_REGISTER_FUNCTION(jamming,detector);
 FIELDLINK_REGISTER_FUNCTION(jamming,detectDraw);
};};};
class Extended_PreInit_EventHandlers {class fieldlink_jamming {init = "call fieldlink_fnc_jamming_preInit";};};
class Extended_PostInit_EventHandlers {class fieldlink_jamming {init = "call fieldlink_fnc_jamming_init";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_jamming_server {allowedTargets = 2; jip = 0;};
 class fieldlink_fnc_jamming_response {allowedTargets = 1; jip = 0;};
};};
class Cfg3DEN {class Attributes {
 class Combo;
 class fieldlink_intel_audio: Combo {
  attributeLoad = "['load',_this,_value] call fieldlink_fnc_jamming_intelAttribute";
  attributeSave = "['save',_this] call fieldlink_fnc_jamming_intelAttribute";
 };
};};
class fieldlink_intel_dialog {
 idd = 15800; movingEnable = 0; enableSimulation = 1; onLoad = "_this call fieldlink_fnc_jamming_intelEditor"; onUnload = "['close'] call fieldlink_fnc_jamming_intelAudio"; class controls {};
};
class fieldlink_jamming_dialog {
 idd = 15500; movingEnable = 0; enableSimulation = 1;
 onLoad = "_this call fieldlink_fnc_jamming_load";
 onUnload = "private _d = _this select 0; if (_d getVariable ['curatorPanel',false]) then {['zeusEnd',_d getVariable ['jammerObject',objNull]] call fieldlink_fnc_jamming_request;};";
 class controls {};
};
class fieldlink_jamming_detectorDialog {
 idd = 15550; movingEnable = 0; enableSimulation = 1;
 onLoad = "[_this select 0,false] call fieldlink_fnc_jamming_detectDraw";
 onUnload = "if (!isNil 'fieldlink_fnc_beacon_mapSave') then {[_this select 0] call fieldlink_fnc_beacon_mapSave;}; if (missionNamespace getVariable ['fieldlink_jamming_hackView',false]) then {['hackCancel',missionNamespace getVariable ['fieldlink_jamming_hackTarget',objNull]] call fieldlink_fnc_jamming_request;fieldlink_jamming_hackView = false;}; ['hud'] call fieldlink_fnc_jamming_detector";
 class controls {};
};
class RscTitles {
 class fieldlink_jamming_detectorHud {
  idd = -1; duration = 1e10; fadeIn = 0; fadeOut = 0;
  onLoad = "uiNamespace setVariable ['fieldlink_jamming_hud',_this select 0]; [_this select 0,true] call fieldlink_fnc_jamming_detectDraw";
  onUnload = "uiNamespace setVariable ['fieldlink_jamming_hud',displayNull]";
  class controls {};
 };
};


// Live controls sit on the approved textured shells. No black focus flashes or pressed offset.
class RscText;
class fieldlink_jamming_centeredText: RscText {style = 2; shadow = 0;};
class RscButton;
class fieldlink_jamming_button: RscButton {
 font = "RobotoCondensedBold"; shadow = 0; style = 2;
 borderSize = 0.001; colorBorder[] = {0.62,0.59,0.46,1};
 colorText[] = {0.92,0.89,0.77,1};colorDisabled[] = {0.52,0.51,0.45,1};
 colorBackground[] = {0.14,0.15,0.12,0.9};
 colorBackgroundActive[] = {0.26,0.25,0.17,1};
 colorFocused[] = {0.22,0.22,0.16,1};
 colorBackgroundDisabled[] = {0.09,0.10,0.08,0.6};colorShadow[] = {0,0,0,0};
 offsetX = 0;offsetY = 0;offsetPressedX = 0;offsetPressedY = 0;
};
class RscEdit;
class fieldlink_jamming_edit: RscEdit {
 font = "RobotoCondensedBold";shadow = 0;style = 2;
 colorText[] = {0.95,0.92,0.8,1};colorBackground[] = {0.08,0.09,0.07,0.9};
 colorSelection[] = {0.6,0.4,0.1,0.8};
};

class fieldlink_jamming_tile: fieldlink_jamming_button {
 colorBackground[] = {0,0,0,0}; colorBackgroundActive[] = {0.8,0.6,0.2,0.12};
 colorFocused[] = {0.8,0.6,0.2,0.08}; colorBackgroundDisabled[] = {0,0,0,0};
};

class fieldlink_intel_contents: fieldlink_jamming_edit {style = 16;};
