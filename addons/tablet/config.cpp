#include "script_component.hpp"
class CfgPatches {class fieldlink_tablet {
 name = "Fieldlink - Communications Tablet"; author = FIELDLINK_AUTHOR;
 requiredVersion = FIELDLINK_REQUIRED_VERSION;
 requiredAddons[] = {"fieldlink_main","cba_main","cba_common","cba_xeh","cba_keybinding","cba_settings","A3_Weapons_F_Items","A3_UI_F","A3_Modules_F","fieldlink_jamming","fieldlink_radios"};
 units[] = {"fieldlink_opBoardPlannerModule","fieldlink_orbatManagerModule","fieldlink_squadManagerModule"}; weapons[] = {"fieldlink_tablet","fieldlink_helmetCamera"}; versionAr[] = {FIELDLINK_VERSION_ARRAY};
};};
class CfgWeapons {
 class CBA_MiscItem; class CBA_MiscItem_ItemInfo;
 class fieldlink_helmetCamera: CBA_MiscItem {
  scope = 2; scopeArsenal = 2; displayName = "Fieldlink Helmet Camera";
  descriptionShort = "Carry to provide a live helmet-camera feed to squadmates using the Fieldlink tablet.";
  model = FIELDLINK_RADIO_ITEM_MODEL;
  picture = FIELDLINK_QPATH(tablet,ui\helmet_camera_icon.paa);
  class ItemInfo: CBA_MiscItem_ItemInfo {mass = 2;};
 };
 class fieldlink_tablet: CBA_MiscItem {
        fieldlink_deviceType = "Tablet";
  scope = 2; scopeArsenal = 2; displayName = "Fieldlink Communications Tablet";
  descriptionShort = "Blue Force Tracking, text messages and shared map markers. Open with Ctrl+Shift+T (rebindable).";
  model = FIELDLINK_RADIO_ITEM_MODEL;
  picture = "\A3\Weapons_F\Data\UI\gear_item_gps_ca.paa";
  class ItemInfo: CBA_MiscItem_ItemInfo {mass = 12;};
 };
};
class CfgFunctions {class fieldlink {class tablet {
 FIELDLINK_REGISTER_FUNCTION(tablet,slotValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotModule);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotApply);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotResolve);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotProvision);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotTick);
 FIELDLINK_REGISTER_FUNCTION(tablet,roleOccupied);
 FIELDLINK_REGISTER_FUNCTION(tablet,slotEden);
 FIELDLINK_REGISTER_FUNCTION(tablet,orbatValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,orbatModule);
 FIELDLINK_REGISTER_FUNCTION(tablet,orbatApply);
 FIELDLINK_REGISTER_FUNCTION(tablet,orbatMissionTargets);
 FIELDLINK_REGISTER_FUNCTION(tablet,orbatEden);
 FIELDLINK_REGISTER_FUNCTION(tablet,planFile);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerPublish);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerServer);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerResponse);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerOpen);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerDisplay);
 FIELDLINK_REGISTER_FUNCTION(tablet,planner);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerImport);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerEden);
 FIELDLINK_REGISTER_FUNCTION(tablet,plannerWatch);

 FIELDLINK_REGISTER_FUNCTION(tablet,uavBranch);
 FIELDLINK_REGISTER_FUNCTION(tablet,uavAllowed);
 FIELDLINK_REGISTER_FUNCTION(tablet,uavServer);
 FIELDLINK_REGISTER_FUNCTION(tablet,uavLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,uavResponse);

 FIELDLINK_REGISTER_FUNCTION(tablet,markerMenuStep);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerEdit);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerMenu);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerMenuEntries);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerTransform);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerKeyMatch);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerDraw);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerVisible);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerAudience);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsCanRead);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsClip);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsArea);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsSelection);
 FIELDLINK_REGISTER_FUNCTION(tablet,history);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsAdvance);
 FIELDLINK_REGISTER_FUNCTION(tablet,commandTargets);
   FIELDLINK_REGISTER_FUNCTION(tablet,orbatData);
   FIELDLINK_REGISTER_FUNCTION(tablet,orbat);
   FIELDLINK_REGISTER_FUNCTION(tablet,markerShareTargets);
   FIELDLINK_REGISTER_FUNCTION(tablet,markerDefaultAudience);
 FIELDLINK_REGISTER_FUNCTION(tablet,commander);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,opsDraw);
 FIELDLINK_REGISTER_FUNCTION(tablet,armorValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,armorContext);
 FIELDLINK_REGISTER_FUNCTION(tablet,armorVehicle);
 FIELDLINK_REGISTER_FUNCTION(tablet,armorTracks);
 FIELDLINK_REGISTER_FUNCTION(tablet,allUnitTracks);
 FIELDLINK_REGISTER_FUNCTION(tablet,airValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,airContext);
 FIELDLINK_REGISTER_FUNCTION(tablet,airTracks);
 FIELDLINK_REGISTER_FUNCTION(tablet,engineerEligible);
 FIELDLINK_REGISTER_FUNCTION(tablet,organization);
 FIELDLINK_REGISTER_FUNCTION(tablet,extraTracks);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportTrackAllowed);

 FIELDLINK_REGISTER_FUNCTION(tablet,armorServer);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportTypes);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportTransition);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportProvider);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportNotify);
 FIELDLINK_REGISTER_FUNCTION(tablet,support);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportTick);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportPinAllowed);
 FIELDLINK_REGISTER_FUNCTION(tablet,supportPin);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalProvider);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalRespiratory);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalExtras);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalSeverity);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalMembers);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalData);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalCollect);
 FIELDLINK_REGISTER_FUNCTION(tablet,medicalReply);
 FIELDLINK_REGISTER_FUNCTION(tablet,medical);
 FIELDLINK_REGISTER_FUNCTION(tablet,alerts);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderCanShare);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderMapVisible);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderMode);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderVisible);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderTransition);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderTargets);
 FIELDLINK_REGISTER_FUNCTION(tablet,drawingAppend);
 FIELDLINK_REGISTER_FUNCTION(tablet,drawingValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,drawingVisible);
 FIELDLINK_REGISTER_FUNCTION(tablet,drawings);
 FIELDLINK_REGISTER_FUNCTION(tablet,drawingLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,orders);
 FIELDLINK_REGISTER_FUNCTION(tablet,orderLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,branchRoles);
 FIELDLINK_REGISTER_FUNCTION(tablet,limit);
 FIELDLINK_REGISTER_FUNCTION(tablet,preInit);
 FIELDLINK_REGISTER_FUNCTION(tablet,access);
 FIELDLINK_REGISTER_FUNCTION(tablet,capabilities);
 FIELDLINK_REGISTER_FUNCTION(tablet,trackAllowed);
 FIELDLINK_REGISTER_FUNCTION(tablet,roleAllowed);
 FIELDLINK_REGISTER_FUNCTION(tablet,markerValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,grid);
 FIELDLINK_REGISTER_FUNCTION(tablet,gridFormat);
 FIELDLINK_REGISTER_FUNCTION(tablet,init);
 FIELDLINK_REGISTER_FUNCTION(tablet,incomingFire);
 FIELDLINK_REGISTER_FUNCTION(tablet,squadValidate);
 FIELDLINK_REGISTER_FUNCTION(tablet,squadColor);
 FIELDLINK_REGISTER_FUNCTION(tablet,mySquad);
 FIELDLINK_REGISTER_FUNCTION(tablet,intel);
 FIELDLINK_REGISTER_FUNCTION(tablet,cameraAllowed);
 FIELDLINK_REGISTER_FUNCTION(tablet,cameraServer);
 FIELDLINK_REGISTER_FUNCTION(tablet,camera);
 FIELDLINK_REGISTER_FUNCTION(tablet,intelData);
 FIELDLINK_REGISTER_FUNCTION(tablet,intelDiary);
 FIELDLINK_REGISTER_FUNCTION(tablet,intelSubjects);
 FIELDLINK_REGISTER_FUNCTION(tablet,intelPage);
 FIELDLINK_REGISTER_FUNCTION(tablet,intelLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,squadServer);
 FIELDLINK_REGISTER_FUNCTION(tablet,squadLocal);
 FIELDLINK_REGISTER_FUNCTION(tablet,open);
 FIELDLINK_REGISTER_FUNCTION(tablet,ui);
 FIELDLINK_REGISTER_FUNCTION(tablet,web);
 FIELDLINK_REGISTER_FUNCTION(tablet,action);
 FIELDLINK_REGISTER_FUNCTION(tablet,request);
 FIELDLINK_REGISTER_FUNCTION(tablet,server);
 FIELDLINK_REGISTER_FUNCTION(tablet,response);
 FIELDLINK_REGISTER_FUNCTION(tablet,snapshot);
 FIELDLINK_REGISTER_FUNCTION(tablet,draw);
 FIELDLINK_REGISTER_FUNCTION(tablet,marker);
 FIELDLINK_REGISTER_FUNCTION(tablet,profile);
            FIELDLINK_REGISTER_FUNCTION(tablet,saves);
 FIELDLINK_REGISTER_FUNCTION(tablet,notification);
 FIELDLINK_REGISTER_FUNCTION(tablet,catalog);
 FIELDLINK_REGISTER_FUNCTION(tablet,view);
 FIELDLINK_REGISTER_FUNCTION(tablet,mail);
 FIELDLINK_REGISTER_FUNCTION(tablet,mailValidate);
};};};
class Extended_PreInit_EventHandlers {class fieldlink_tablet {init = "call fieldlink_fnc_tablet_preInit";};};
class Extended_PostInit_EventHandlers {class fieldlink_tablet {init = "call fieldlink_fnc_tablet_init";};};
class CfgRemoteExec {class Functions {
 class fieldlink_fnc_tablet_plannerServer {allowedTargets = 2; jip = 0;};
 class fieldlink_fnc_tablet_plannerResponse {allowedTargets = 1; jip = 0;};
 class fieldlink_fnc_tablet_medicalCollect {allowedTargets = 0; jip = 0;};
 class fieldlink_fnc_tablet_medicalReply {allowedTargets = 2; jip = 0;};
 class fieldlink_fnc_tablet_server {allowedTargets = 2; jip = 0;};
 class fieldlink_fnc_tablet_response {allowedTargets = 1; jip = 0;};
 class fieldlink_fnc_tablet_squadLocal {allowedTargets = 0; jip = 0;};
};};
class fieldlink_tablet_dialog {
 idd = FIELDLINK_TABLET_IDD; movingEnable = 0; enableSimulation = 1;
 onLoad = "uiNamespace setVariable ['fieldlink_tablet_display',_this select 0]; ['build'] call fieldlink_fnc_tablet_ui";
 onUnload = "['stopPreview'] call fieldlink_fnc_tablet_notification; ['stop'] call fieldlink_fnc_tablet_camera; ['save',_this select 0] call fieldlink_fnc_tablet_view; uiNamespace setVariable ['fieldlink_tablet_display',displayNull]";
 class controls {};
};
class RscButton;
class fieldlink_tablet_key: RscButton {
 colorText[] = {0,0,0,0}; colorBackground[] = {0,0,0,0}; colorBackgroundActive[] = {1,1,1,0.12};
 colorBackgroundDisabled[] = {0,0,0,0}; colorFocused[] = {0,0,0,0}; colorShadow[] = {0,0,0,0}; borderSize = 0;
};
class RscMapControl;
class fieldlink_tablet_satellite: RscMapControl {
 ptsPerSquareRoad = 6; ptsPerSquareObj = 9; showCountourInterval = 0;
 scaleMin = 0.001; scaleMax = 1; scaleDefault = 0.16;
 maxSatelliteAlpha = 0.85; alphaFadeStartScale = 0.35; alphaFadeEndScale = 0.4;
 colorBackground[] = {0.969,0.957,0.949,1}; colorSea[] = {0.467,0.631,0.851,0.5};
 colorForest[] = {0.4,1,0.4,0.3}; colorForestBorder[] = {0,0,0,0};
 colorRocks[] = {0,0,0,0.3}; colorRocksBorder[] = {0,0,0,0}; colorLevels[] = {0,0,0,1};
 colorMainCountlines[] = {1,0,0,1}; colorCountlines[] = {1,0,0,0.5};
 colorMainCountlinesWater[] = {0.491,0.577,0.702,0.6}; colorCountlinesWater[] = {0.491,0.577,0.702,0.3};
 colorPowerLines[] = {0.1,0.1,0.1,1}; colorRailWay[] = {0.8,0.2,0,1};
 colorNames[] = {0,0,0,1}; colorInactive[] = {1,1,1,0.5}; colorOutside[] = {0.5,0.5,0.5,1};
 colorTracks[] = {0.84,0.76,0.65,1}; colorTracksFill[] = {0.84,0.76,0.65,1};
 colorRoads[] = {1,0.8,0,1}; colorRoadsFill[] = {1,0.8,0,1};
 colorMainRoads[] = {1,0.6,0.4,1}; colorMainRoadsFill[] = {1,0.6,0.4,1};
 colorGrid[] = {0.1,0.1,0.1,0.6};
};
class fieldlink_tablet_topo: fieldlink_tablet_satellite {maxSatelliteAlpha = 0;};

// Local Chromium only. No external URL permission prompt or network dependency.
class fieldlink_tablet_browser {
 type = 106; idc = -1; style = 0; deletable = 1;
 x = 0; y = 0; w = 1; h = 1;
 colorBackground[] = {0,0,0,0};
 allowExternalURL = 0; url = "";
};

// Native menus stay in the same rendering layer as the map.
class fieldlink_tablet_menuButton: RscButton {
 style = 0; colorText[] = {1,1,1,1};
 colorBackground[] = {0.08,0.12,0.08,0.85}; colorBackgroundActive[] = {0.3,0.4,0.25,0.2};
 colorFocused[] = {0,0,0,0}; colorShadow[] = {0,0,0,0}; borderSize = 0;
 offsetX = 0; offsetY = 0; offsetPressedX = 0; offsetPressedY = 0;
};

class RscText;
class fieldlink_tablet_menuLabel: RscText {
 colorText[] = {1,1,1,1};
 colorDisabled[] = {1,1,1,1};
};
class RscTitles {
 class fieldlink_tablet_supportHUD {
  idd = -1; duration = 1e10; fadeIn = 0; fadeOut = 0; movingEnable = 0;
  onLoad = "uiNamespace setVariable ['fieldlink_tablet_supportHUD',_this select 0]";
  onUnload = "uiNamespace setVariable ['fieldlink_tablet_supportHUD',displayNull]";
  class controls {
   class Request: RscText {
    idc = 1; style = 16; lineSpacing = 1;
    x = "safeZoneX + safeZoneW * 0.015"; y = "safeZoneY + safeZoneH * 0.26";
    w = "safeZoneW * 0.27"; h = "safeZoneH * 0.3";
    sizeEx = "safeZoneH * 0.022";
    colorText[] = {0.94,0.94,0.88,1}; colorBackground[] = {0.04,0.06,0.04,0.5};
    text = "";
   };
  };
 };
};

class fieldlink_slotEditor {
 idd = 17892; movingEnable = 0; enableSimulation = 1;
 onLoad = "['load',_this select 0] call fieldlink_fnc_tablet_slotEden";
 class controls {};
};
class fieldlink_orbatEditor {
 idd = 17891; movingEnable = 0; enableSimulation = 1;
 onLoad = "['load',_this select 0] call fieldlink_fnc_tablet_orbatEden";
 class controls {};
};
class fieldlink_opBoardPlanner {
 idd = 17890; movingEnable = 0; enableSimulation = 1;
 onLoad = "['load',_this select 0] call fieldlink_fnc_tablet_plannerDisplay";
 onUnload = "['unload',_this select 0] call fieldlink_fnc_tablet_plannerDisplay";
 class controls {};
};
class CfgVehicles {
 class Logic;
 class Module_F: Logic {class AttributesBase {class Edit;};class ModuleDescription;};
 class fieldlink_squadManagerModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "Squad Manager"; category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_tablet_slotModule"; functionPriority = 21; isGlobal = 0; isTriggerActivated = 0; isDisposable = 0;
  class Attributes: AttributesBase {
   class Slots: Edit {
    property = "fieldlink_slotPlan"; displayName = "Slot assignments"; control = "fieldlink_slotAttribute";typeName = "STRING";defaultValue = "'[]'";
    expression = "_this setVariable ['fieldlink_slotPlan',_value];";
    tooltip = "Sync to the group leader, open the editor, and configure each slot. Optionally sync to its OrBat Manager. Acquiring a tablet applies the assigned role and squad programmer presets.";
   };
  };
  class ModuleDescription: ModuleDescription {description = "Assign tablet roles, fireteams, duties and radio programmer presets to mission slots. No automatic retuning. Server role limits still apply. Sync to a group leader and optionally the existing OrBat Manager.";};
 };
 class fieldlink_orbatManagerModule: Module_F {
  scope = 2; scopeCurator = 0; displayName = "OrBat Manager"; category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = "fieldlink_fnc_tablet_orbatModule"; functionPriority = 20; isGlobal = 0; isTriggerActivated = 0; isDisposable = 0;
  class Attributes: AttributesBase {
   class Roster: Edit {
    property = "fieldlink_orbatPlan"; displayName = "Company roster"; control = "fieldlink_orbatAttribute";
    typeName = "STRING"; defaultValue = "'[]'"; expression = "_this setVariable ['fieldlink_orbatPlan',_value];";
    tooltip = "Define a company, its platoons and existing Eden groups. Initializes once on the server; later tablet edits are preserved. No automatic role or radio assignment.";
   };
  };
  class ModuleDescription: ModuleDescription {description = "One module per company. Edit the roster, assign pre-grouped squads and optional platoon HQ groups. All same-side tablet users can view the roster. BFC can edit companies and platoons.";};
 };
 class fieldlink_opBoardPlannerModule: Module_F {
  scope = 2; scopeCurator = 2; displayName = "Op Board Planner"; category = "fieldlink_modules"; author = FIELDLINK_AUTHOR;
  function = ""; curatorInfoType = ""; isGlobal = 0; isTriggerActivated = 0; isDisposable = 0;
  class Attributes: AttributesBase {
   class Plan: Edit {
    property = "fieldlink_opBoard_plan"; displayName = "Private planning draft"; control = "fieldlink_opBoardAttribute";
    typeName = "STRING"; defaultValue = "'[]'"; expression = "_this setVariable ['fieldlink_opBoard_plan',_value];";
    tooltip = "Author and export on the normal map. This module never publishes on mission start. Load an exported plan using the tablet or Zeus planner to publish it.";
   };
  };
  class ModuleDescription: ModuleDescription {description = "Author private Op Board plans and export portable files. Select a file and Load to publish during the mission. No automatic publication.";};
 };
};
class Cfg3DEN {class Attributes {class Edit;
class fieldlink_slotAttribute: Edit {
 attributeLoad = "['attributeLoad',_this,_value] call fieldlink_fnc_tablet_slotEden";
 attributeSave = "['attributeSave',_this] call fieldlink_fnc_tablet_slotEden";
};
class fieldlink_orbatAttribute: Edit {
 attributeLoad = "['attributeLoad',_this,_value] call fieldlink_fnc_tablet_orbatEden";
 attributeSave = "['attributeSave',_this] call fieldlink_fnc_tablet_orbatEden";
};
class fieldlink_opBoardAttribute: Edit {
 attributeLoad = "['load',_this,_value] call fieldlink_fnc_tablet_plannerEden";
 attributeSave = "['save',_this] call fieldlink_fnc_tablet_plannerEden";
};};};
