#include "script_component.hpp"
class CfgPatches {class fieldlink_emp {
 name = "Fieldlink - EMP"; author = FIELDLINK_AUTHOR; requiredVersion = FIELDLINK_REQUIRED_VERSION;
 requiredAddons[] = {"fieldlink_main","fieldlink_radios","fieldlink_jamming","fieldlink_tablet","fieldlink_phone","fieldlink_speaker","fieldlink_beacon","A3_Modules_F","cba_settings"};
 units[] = {"fieldlink_emp_module","fieldlink_emp_zeus","fieldlink_emp_deviceZeus","fieldlink_emp_protectionZeus"};weapons[] = {};versionAr[] = {FIELDLINK_VERSION_ARRAY};
};};
class CfgFunctions {class fieldlink {class emp {
FIELDLINK_REGISTER_FUNCTION(emp,activate);
FIELDLINK_REGISTER_FUNCTION(emp,apply);
FIELDLINK_REGISTER_FUNCTION(emp,bind);
FIELDLINK_REGISTER_FUNCTION(emp,category);
FIELDLINK_REGISTER_FUNCTION(emp,convert);
FIELDLINK_REGISTER_FUNCTION(emp,damageLocal);
FIELDLINK_REGISTER_FUNCTION(emp,device);
FIELDLINK_REGISTER_FUNCTION(emp,effects);
FIELDLINK_REGISTER_FUNCTION(emp,electronic);
FIELDLINK_REGISTER_FUNCTION(emp,init);
FIELDLINK_REGISTER_FUNCTION(emp,items);
FIELDLINK_REGISTER_FUNCTION(emp,localTick);
FIELDLINK_REGISTER_FUNCTION(emp,merge);
FIELDLINK_REGISTER_FUNCTION(emp,module);
FIELDLINK_REGISTER_FUNCTION(emp,notice);
FIELDLINK_REGISTER_FUNCTION(emp,panel);
FIELDLINK_REGISTER_FUNCTION(emp,preInit);
FIELDLINK_REGISTER_FUNCTION(emp,profile);
FIELDLINK_REGISTER_FUNCTION(emp,pulse);
FIELDLINK_REGISTER_FUNCTION(emp,recover);
FIELDLINK_REGISTER_FUNCTION(emp,repair);
FIELDLINK_REGISTER_FUNCTION(emp,register);
FIELDLINK_REGISTER_FUNCTION(emp,worldEffect);
FIELDLINK_REGISTER_FUNCTION(emp,repairAllowed);
FIELDLINK_REGISTER_FUNCTION(emp,request);
FIELDLINK_REGISTER_FUNCTION(emp,tick);
FIELDLINK_REGISTER_FUNCTION(emp,transfer);
FIELDLINK_REGISTER_FUNCTION(emp,zeus);
};};};
class Extended_PreInit_EventHandlers {class fieldlink_emp {init = "call fieldlink_fnc_emp_preInit";};};
class Extended_Init_EventHandlers {class All {class fieldlink_emp_configDevice {init = "_this call fieldlink_fnc_emp_register";};};};
class Extended_PostInit_EventHandlers {class fieldlink_emp {init = "call fieldlink_fnc_emp_init";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_emp_notice {allowedTargets = 1;jip = 0;};
 class fieldlink_fnc_emp_request {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_emp_repair {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_emp_transfer {allowedTargets = 2;jip = 0;};
 class fieldlink_fnc_emp_damageLocal {allowedTargets = 0;jip = 0;};
 class fieldlink_fnc_emp_device {allowedTargets = 0;jip = 1;};
 class fieldlink_fnc_emp_effects {allowedTargets = 0;jip = 0;};
};};
class CfgVehicles {
 class Logic;
 class Module_F: Logic {class AttributesBase {class Edit;class Checkbox;};class ModuleDescription;};
 class fieldlink_emp_module: Module_F {
 scope = 2;scopeCurator = 0;displayName = "EMP Device / Pulse";category = "fieldlink_modules";author = FIELDLINK_AUTHOR;
 function = "fieldlink_fnc_emp_module";isGlobal = 0;isTriggerActivated = 0;isDisposable = 0;
 class Attributes: AttributesBase {
class Radius: Edit {property = "fieldlink_emp_Radius"; displayName = "Pulse radius (metres)"; typeName = "NUMBER"; defaultValue = "500"; expression = "_this setVariable ['Radius',_value];";};
class Power: Edit {property = "fieldlink_emp_Power"; displayName = "Pulse strength (0-100)"; typeName = "NUMBER"; defaultValue = "100"; expression = "_this setVariable ['Power',_value];";};
class Mode: Edit {property = "fieldlink_emp_Mode"; displayName = "Mode: -1 settings, 0 Arcade, 1 Realism"; typeName = "NUMBER"; defaultValue = "-1"; expression = "_this setVariable ['Mode',_value];";};
class Cooldown: Edit {property = "fieldlink_emp_Cooldown"; displayName = "Reusable cooldown (seconds)"; typeName = "NUMBER"; defaultValue = "60"; expression = "_this setVariable ['Cooldown',_value];";};
class Reusable: Checkbox {property = "fieldlink_emp_Reusable"; displayName = "Reusable device"; typeName = "BOOL"; defaultValue = "false"; expression = "_this setVariable ['Reusable',_value];";};
class AutoStart: Checkbox {property = "fieldlink_emp_AutoStart"; displayName = "Activate at mission start"; typeName = "BOOL"; defaultValue = "false"; expression = "_this setVariable ['AutoStart',_value];";};
class PlayerActivation: Checkbox {property = "fieldlink_emp_PlayerActivation"; displayName = "Allow nearby players to activate synced device"; typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['PlayerActivation',_value];";};
class Vehicles: Checkbox {property = "fieldlink_emp_Vehicles"; displayName = "Affect vehicles"; typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['Vehicles',_value];";};
class Equipment: Checkbox {property = "fieldlink_emp_Equipment"; displayName = "Affect electronics"; typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['Equipment',_value];";};
class Intercom: Checkbox {property = "fieldlink_emp_Intercom"; displayName = "Affect vehicle intercoms"; typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['Intercom',_value];";};
class Effects: Checkbox {property = "fieldlink_emp_Effects"; displayName = "Sound and visual effects"; typeName = "BOOL"; defaultValue = "true"; expression = "_this setVariable ['Effects',_value];";};
 };
 class ModuleDescription: ModuleDescription {description = "Sync to triggers, hack targets or objects/vehicles. Trigger rising edges and successful hacks activate the pulse. Auto-start is off by default. Synced objects supply the pulse position.";sync[] = {"Anything","EmptyDetector"};};
 };
 class fieldlink_emp_zeus: Module_F {scope = 1;scopeCurator = 2;displayName = "Fire EMP Pulse";category = "fieldlink_modules";curatorCanAttach = 1;function = "";isGlobal = 1;isDisposable = 0;};
 class fieldlink_emp_deviceZeus: fieldlink_emp_zeus {displayName = "Set Up EMP Device";};
 class fieldlink_emp_protectionZeus: fieldlink_emp_zeus {displayName = "Configure EMP Protection";};
};
class Cfg3DEN {class Object {class AttributeCategories {class fieldlink_emp_attributes {
 displayName = "Fieldlink EMP";collapsed = 1;class Attributes {
class fieldlink_emp_resistance {displayName = "Resistance (-1 inherits, 100 immune)";property = "fl_emp_resistance";control = "Edit";typeName = "NUMBER";defaultValue = "-1";expression = "_this setVariable ['fl_emp_resistance',_value,true];";};
class fieldlink_emp_recovery_type {displayName = "Realism recovery: inherit / timer / repair";property = "fl_emp_recovery_type";control = "Edit";typeName = "STRING";defaultValue = "''";expression = "_this setVariable ['fl_emp_recovery_type',_value,true];";};
class fieldlink_emp_recovery_time {displayName = "Realism recovery seconds (-1 inherits, 0 never)";property = "fl_emp_recovery_time";control = "Edit";typeName = "NUMBER";defaultValue = "-1";expression = "_this setVariable ['fl_emp_recovery_time',_value,true];";};
class fieldlink_emp_intercom_resistance {displayName = "Intercom resistance (-1 inherits)";property = "fl_emp_intercom_resistance";control = "Edit";typeName = "NUMBER";defaultValue = "-1";expression = "_this setVariable ['fl_emp_intercom_resistance',_value,true];";};
};};};};};
class fieldlink_emp_dialog {idd = FIELDLINK_EMP_IDD;movingEnable = 0;enableSimulation = 1;class controls {};};
