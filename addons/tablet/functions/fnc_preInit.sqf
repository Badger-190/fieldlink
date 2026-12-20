#include "\z\fieldlink\addons\main\script_function.hpp"
{
 _x params ["_key","_label","_default","_unlimited"];
 ["fieldlink_tablet_"+_key+"Limit","EDITBOX",[_label+" slots per side","Whole numbers only. Zero disables new logins; invalid text is treated as zero. Lowering a limit does not eject existing users."],[FIELDLINK_SETTINGS_TABLET,"Roles and BFT"],_default,1] call CBA_fnc_addSetting;
 ["fieldlink_tablet_"+_key+"Unlimited","CHECKBOX",[_label+" unlimited","Ignore the numeric limit for this role."],[FIELDLINK_SETTINGS_TABLET,"Roles and BFT"],_unlimited,1] call CBA_fnc_addSetting;
} forEach [["commander","Battlefield Commander","1",false],["platoon","Platoon Leader","4",true],["squad","Squad Leader","12",true]];
["fieldlink_tablet_unassignedBft","CHECKBOX",["Expanded tablet access for unassigned players","Players without an applied team assignment receive all current non-Commander apps, including Medical and squad setup, plus Squad Leader-level BFT. Assignments replace this access. Does not grant Battlefield Commander identity or future Commander tools."],[FIELDLINK_SETTINGS_TABLET,"Roles and BFT"],false,1] call CBA_fnc_addSetting;

["fieldlink_tablet_supportSplit","CHECKBOX",["Split RTO into JTAC and Forward Observer","Assigned RTOs select a specialty, changes require their leader's approval."],[FIELDLINK_SETTINGS_TABLET,"Support"],false,1] call CBA_fnc_addSetting;
["fieldlink_tablet_supportRealism","CHECKBOX",["Detailed support forms","Require the CAS and Medevac forms for everyone. Transport and resupply remain simple."],[FIELDLINK_SETTINGS_TABLET,"Support"],false,1] call CBA_fnc_addSetting;
["fieldlink_tablet_medicMedevac","CHECKBOX",["Allow medics to request Medevac","Assigned medics may request evacuation, without CAS or artillery access."],[FIELDLINK_SETTINGS_TABLET,"Support"],true,1] call CBA_fnc_addSetting;

["fieldlink_tablet_allowAllUnits","CHECKBOX",["Allow All Units BFT view","Allow every tablet user to toggle friendly leader markers across the side. Does not grant command tools or enemy information."],[FIELDLINK_SETTINGS_TABLET,"Roles and BFT"],false,1] call CBA_fnc_addSetting;

{
 ["fieldlink_tablet_uavClasses"+_x,"EDITBOX",["Additional "+_x+" drone classes","Comma, semicolon or space-separated CfgVehicles classnames or base classes. Adds drones to this branch alongside defaults; non-drones and enemies remain excluded. Shared classes can appear in multiple branches. Changes apply while running."],[FIELDLINK_SETTINGS_TABLET,"UAV"],"",1] call CBA_fnc_addSetting;
} forEach ["Infantry","Armor","Air"];

["fieldlink_tablet_trackAiGroups","CHECKBOX",["Track friendly AI groups","Show one leader/vehicle marker per living, entirely AI-controlled group on your side in every BFT branch. Mixed player groups remain under normal player tracking. Applies immediately."],[FIELDLINK_SETTINGS_TABLET,"Roles and BFT"],false,1] call CBA_fnc_addSetting;

[["Fieldlink","Tablet"],"markerRotate","Rotate selected map marker (hold and drag)",{false},{false},[FIELDLINK_KEY_LCTRL,[false,false,false]]] call CBA_fnc_addKeybind;
[["Fieldlink","Tablet"],"markerResize","Resize Op Board marker (hold and drag)",{false},{false},[FIELDLINK_KEY_LALT,[false,false,false]]] call CBA_fnc_addKeybind;
