#include "script_component.hpp"
class CfgPatches {class fieldlink_broadcast {
 name = "Fieldlink - Broadcast Stations";author = FIELDLINK_AUTHOR;requiredVersion = FIELDLINK_REQUIRED_VERSION;
 requiredAddons[] = {"fieldlink_main","fieldlink_voice","fieldlink_speaker","fieldlink_radios","fieldlink_jamming","A3_Props_F_Decade_Objectives","A3_Modules_F","cba_keybinding"};
 units[] = {"fieldlink_broadcast_terminal","fieldlink_broadcast_zeus"};weapons[] = {};versionAr[] = {FIELDLINK_VERSION_ARRAY};
};};
class CfgVehicles {
 class RuggedTerminal_Base_F;
 // Preserve the stock parent when adding EMP support to the original hub.
 class RuggedTerminal_01_communications_hub_F: RuggedTerminal_Base_F {fl_emp_electronic = 1;};
 class fieldlink_broadcast_terminal: RuggedTerminal_01_communications_hub_F {
  scope = 2;scopeCurator = 2;displayName = "Broadcast Radio Station";author = FIELDLINK_AUTHOR;
  editorCategory = FIELDLINK_STRINGIFY(FIELDLINK_CATEGORY);editorSubcategory = "fieldlink_equipment";
  fl_emp_electronic = 1;fl_emp_recovery_type = "timer";armor = 30;
  class Attributes {
   class fieldlink_broadcast_name {property = "fieldlink_broadcast_name";displayName = "Station name";tooltip = "Leave blank for first-use setup.";control = "Edit";typeName = "STRING";defaultValue = "''";expression = "_this setVariable ['fieldlink_broadcast_name',_value,true]";};
   class fieldlink_broadcast_frequency {property = "fieldlink_broadcast_frequency";displayName = "Broadcast frequency (88-108 MHz)";control = "Edit";typeName = "NUMBER";defaultValue = "100";expression = "_this setVariable ['fieldlink_broadcast_frequency',_value,true]";};
   class fieldlink_broadcast_range {property = "fieldlink_broadcast_range";displayName = "Coverage range (metres)";control = "Edit";typeName = "NUMBER";defaultValue = "5000";expression = "_this setVariable ['fieldlink_broadcast_range',_value,true]";};
   class fieldlink_broadcast_realism {property = "fieldlink_broadcast_realism";displayName = "Realistic reception";tooltip = "Terrain, antenna height, distance and active jammers affect reception. Off means Arcade.";control = "Checkbox";typeName = "BOOL";defaultValue = "false";expression = "_this setVariable ['fieldlink_broadcast_realism',_value,true]";};
   class fieldlink_broadcast_microphone {property = "fieldlink_broadcast_microphone";displayName = "Allow live announcements";control = "Checkbox";typeName = "BOOL";defaultValue = "true";expression = "_this setVariable ['fieldlink_broadcast_microphone',_value,true]";};
   class fieldlink_broadcast_playlist {property = "fieldlink_broadcast_playlist";displayName = "Server playlist titles (SQF array)";tooltip = "Example: ['Track One','Track Two']. Titles from the server MP3 library. Can also be queued at runtime.";control = "Edit";typeName = "STRING";defaultValue = "'[]'";expression = "_this setVariable ['fieldlink_broadcast_playlist',_value]";};
   class fieldlink_broadcast_autoplay {property = "fieldlink_broadcast_autoplay";displayName = "Start broadcast automatically";control = "Checkbox";typeName = "BOOL";defaultValue = "false";expression = "_this setVariable ['fieldlink_broadcast_autoplay',_value]";};
  };
 };
 class Logic;class Module_F: Logic {};
 class fieldlink_broadcast_zeus: Module_F {
  scope = 1;scopeCurator = 2;displayName = "Configure Broadcast Station";category = "fieldlink_modules";
  function = "";isDisposable = 1;isGlobal = 1;isTriggerActivated = 0;curatorCanAttach = 1;
 };
};
class CfgFunctions {class fieldlink {class broadcast {
 FIELDLINK_REGISTER_FUNCTION(broadcast,preInit);
 FIELDLINK_REGISTER_FUNCTION(broadcast,init);
 FIELDLINK_REGISTER_FUNCTION(broadcast,register);
 FIELDLINK_REGISTER_FUNCTION(broadcast,tick);
 FIELDLINK_REGISTER_FUNCTION(broadcast,diagnostics);
 FIELDLINK_REGISTER_FUNCTION(broadcast,server);
 FIELDLINK_REGISTER_FUNCTION(broadcast,request);
 FIELDLINK_REGISTER_FUNCTION(broadcast,response);
 FIELDLINK_REGISTER_FUNCTION(broadcast,ui);
 FIELDLINK_REGISTER_FUNCTION(broadcast,scan);
 FIELDLINK_REGISTER_FUNCTION(broadcast,bind);
 FIELDLINK_REGISTER_FUNCTION(broadcast,input);
 FIELDLINK_REGISTER_FUNCTION(broadcast,receiver);
 FIELDLINK_REGISTER_FUNCTION(broadcast,quality);
 FIELDLINK_REGISTER_FUNCTION(broadcast,profile);
 FIELDLINK_REGISTER_FUNCTION(broadcast,advance);
 FIELDLINK_REGISTER_FUNCTION(broadcast,module);
 };};};
class Extended_PreInit_EventHandlers {class fieldlink_broadcast {init = "call fieldlink_fnc_broadcast_preInit";};};
class Extended_PostInit_EventHandlers {class fieldlink_broadcast {init = "call fieldlink_fnc_broadcast_init";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_broadcast_server {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_broadcast_response {allowedTargets = 1;jip = 0;};
};};
class RscText;
class fieldlink_broadcast_status: RscText {style = 16;};
class fieldlink_broadcast_dialog {idd = 17900;movingEnable = 0;enableSimulation = 1;
 onLoad = "['load',_this select 0] call fieldlink_fnc_broadcast_ui";
 onUnload = "['close'] call fieldlink_fnc_broadcast_ui";class controls {};
};
