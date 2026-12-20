#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {
 fieldlink_tablet_slots = [];fieldlink_tablet_slotNext = 0;fieldlink_tablet_slotClaims = createHashMap;
 [{call FIELDLINK_FUNC(tablet,slotTick);},2] call CBA_fnc_addPerFrameHandler;
 addMissionEventHandler ["EntityRespawned",{
  params ["_new","_old"];
  {if ((_x select 5) == _old) then {_x set [5,_new];};} forEach fieldlink_tablet_slots;
 }];
 fieldlink_tablet_orbatMission = []; fieldlink_tablet_orbatNext = 0;
 fieldlink_tablet_commandPlatoons = createHashMap;
 fieldlink_tablet_companies = createHashMap;
 fieldlink_tablet_orbatNames = createHashMap;
 fieldlink_tablet_orbatRevision = 0; fieldlink_tablet_operations = createHashMap; fieldlink_tablet_announcements = []; fieldlink_tablet_announcementId = 0;
 fieldlink_tablet_flights = createHashMap; fieldlink_tablet_squadrons = createHashMap;
 fieldlink_tablet_orgTokens = createHashMap;
 fieldlink_tablet_pilotTypes = createHashMap; fieldlink_tablet_mechanizedLinks = createHashMap;
 fieldlink_tablet_engineerDuties = createHashMap; fieldlink_tablet_engineerCrews = createHashMap; fieldlink_tablet_engineerServices = createHashMap;
 fieldlink_tablet_armorCrews = createHashMap; fieldlink_tablet_armorPlatoons = createHashMap;
 fieldlink_tablet_supportRecords = []; fieldlink_tablet_supportRevision = 0;
 fieldlink_tablet_specialties = createHashMap; fieldlink_tablet_specialtyRequests = createHashMap;
 [{call FIELDLINK_FUNC(tablet,supportTick);},2] call CBA_fnc_addPerFrameHandler;
 fieldlink_tablet_drawings = []; fieldlink_tablet_drawingId = 0;
 fieldlink_tablet_orders = []; fieldlink_tablet_orderId = 0; fieldlink_tablet_orderRevision = 0;
 addMissionEventHandler ["EntityKilled",{
  params ["_unit"];
  if (_unit isKindOf "CAManBase") then {_unit setVariable ["fieldlink_tablet_casualtyGroup",group _unit]; _unit setVariable ["fieldlink_tablet_casualtyUID",getPlayerUID _unit];};
 }];
 fieldlink_tablet_medicalTicket = 0; fieldlink_tablet_alertId = 0; fieldlink_tablet_alertBoxes = createHashMap;
 fieldlink_tablet_contacts = []; fieldlink_tablet_squads = createHashMap;
 fieldlink_tablet_mailboxes = createHashMap; fieldlink_tablet_mailTokens = createHashMap; fieldlink_tablet_mailId = 0;
 fieldlink_tablet_sessions = createHashMap; fieldlink_tablet_markers = []; fieldlink_tablet_nextMarker = 1;
};
if (!hasInterface) exitWith {};
fieldlink_tablet_opsState = []; fieldlink_tablet_opsSide = ""; fieldlink_tablet_opsCache = createHashMap;
fieldlink_tablet_opsDraft = ["",[],[],[]]; fieldlink_tablet_opsDraftLoaded = false; fieldlink_tablet_opsDraftRevision = 0;
fieldlink_tablet_opsSelection = ["","manual",0]; fieldlink_tablet_opsLife = objNull; fieldlink_tablet_opsArmed = false; fieldlink_tablet_opsBusy = false;
addMissionEventHandler ["EntityKilled",{params ["_unit"]; if (_unit == player) then {fieldlink_tablet_opsArmed = false; fieldlink_tablet_opsLife = objNull;};}];
addMissionEventHandler ["EntityRespawned",{params ["_unit","_old"]; if (_unit == player || {_old == player}) then {fieldlink_tablet_opsArmed = false; fieldlink_tablet_opsLife = objNull;};}];
fieldlink_tablet_opsIncoming = createHashMap; fieldlink_tablet_opsSavedSignature = ""; fieldlink_tablet_opsUpload = [];
fieldlink_tablet_allUnitsState = [false,false];
fieldlink_tablet_supportPinned = -1; fieldlink_tablet_supportComputer = -1;
[{["tick"] call FIELDLINK_FUNC(tablet,supportPin);},0.25] call CBA_fnc_addPerFrameHandler;
fieldlink_tablet_supportClient = []; fieldlink_tablet_supportCursor = 0; fieldlink_tablet_supportSide = "";
fieldlink_tablet_supportState = []; fieldlink_tablet_supportMarkers = []; fieldlink_tablet_supportReceived = -100;
addMissionEventHandler ["Draw3D",{
 if (fieldlink_tablet_role == "" || {!alive player} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {diag_tickTime-fieldlink_tablet_supportReceived > 8}) exitWith {};
 {private _r = _x; if ((_r select 0) in fieldlink_tablet_supportMarkers && {(_r select 4) == getPlayerUID player} && {(_r select 1) == str side group player} && {!((_r select 9) in ["Completed","Cancelled","Unable"])}) then {
  private _labels = if ((_r select 6) == "Transport") then {["Pickup","Drop-off"]} else {if (count (_r select 7) == 3) then {["IP/BP","Target","Egress"]} else {["Location"]}};
  {drawIcon3D ["\A3\ui_f\data\Map\Markers\Military\dot_CA.paa",[1,.85,.3,1],ASLToAGL [_x select 0,_x select 1,getTerrainHeightASL _x+3],1,1,0,format ["Support #%1 %2",_r select 0,_labels select _forEachIndex],1,.03,"RobotoCondensed"];} forEach (_r select 7);
 };} forEach fieldlink_tablet_supportClient;
}];
// HEMTT 1.24's parser predates the documented 2.20 browser command.
// Compile this fixed engine adapter once, never code supplied by the page.
fieldlink_tablet_browserAction = compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";
fieldlink_tablet_drawingsClient = []; fieldlink_tablet_replay = []; fieldlink_tablet_debrief = false; fieldlink_tablet_ordersClient = []; fieldlink_tablet_orderCursor = 0; fieldlink_tablet_orderSide = ""; fieldlink_tablet_orderReceived = -100; fieldlink_tablet_orderTargets = []; fieldlink_tablet_orderMode = "";
fieldlink_tablet_alerts = []; fieldlink_tablet_alertCursor = 0; fieldlink_tablet_alertSide = ""; fieldlink_tablet_alertAfter = serverTime;
fieldlink_tablet_mailAlertAfter = serverTime; fieldlink_tablet_mailSoundAt = -10;
fieldlink_tablet_mail = []; fieldlink_tablet_mailRead = []; fieldlink_tablet_mailCursor = 0; fieldlink_tablet_mailSide = ""; fieldlink_tablet_directory = [];
private _emptyTeam = [["","",false,false],["","",false,false],["","",false,false],["","",false,false]];
fieldlink_tablet_squadDraft = [(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_tablet_squadProfile",[]]] call fieldlink_fnc_tablet_squadValidate;
if (fieldlink_tablet_squadDraft isEqualTo []) then {fieldlink_tablet_squadDraft = ["",["RED","BLUE"],[+_emptyTeam,+_emptyTeam]];};
fieldlink_tablet_squadDirectory = [];
fieldlink_tablet_sessionPlayer = objNull; fieldlink_tablet_sessionSide = sideUnknown;
fieldlink_tablet_branch = ""; fieldlink_tablet_access = ["","","Infantryman",[],""];
fieldlink_tablet_role = ""; fieldlink_tablet_data = [[],[]]; fieldlink_tablet_received = -100;
fieldlink_tablet_prefs = [ ["home","bft","settings","home","bft","settings"],true,true,true,true,false,6,[0,0],[5,5],[0,5],[1,5] ];
fieldlink_tablet_roles = [];
[["Fieldlink","Tablet"],"openTablet","Open communications tablet",{call fieldlink_fnc_tablet_open},{false},[FIELDLINK_KEY_T,[true,true,false]]] call CBA_fnc_addKeybind;
[{
 if (isNull player) exitWith {};
 call FIELDLINK_FUNC(tablet,plannerWatch);
 if ((uiNamespace getVariable ["fieldlink_tablet_display",displayNull]) getVariable ["planner",false]) exitWith {};
 ["tick"] call FIELDLINK_FUNC(tablet,opsLocal);
 if (fieldlink_tablet_role != "" && {player != fieldlink_tablet_sessionPlayer || {!alive player} || {side group player != fieldlink_tablet_sessionSide} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}}) then {
  fieldlink_tablet_role = ""; fieldlink_tablet_access = ["","","Infantryman",[],""]; fieldlink_tablet_data = [[],[],[]]; fieldlink_tablet_received = -100;
  private _display = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
  if (!isNull _display) then {_display closeDisplay 2;};
 };
 if (alive player && {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {["slotSync"] call FIELDLINK_FUNC(tablet,request);};
 private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
 if (isNull _d) exitWith {};
 if (!(missionNamespace getVariable ["fieldlink_uiItemTablet",""] in (items player + assignedItems player))) exitWith {_d closeDisplay 2;};
 if (!alive player || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}) exitWith {_d closeDisplay 2;};
 if ((_d getVariable ["page",""]) in ["flight","squadron","myflight","engineer","teamservices"] && {fieldlink_tablet_role != ""}) then {["orgSync"] call FIELDLINK_FUNC(tablet,request);};
 if ((_d getVariable ["page",""]) in ["crew","platoon","mycrew"] && {fieldlink_tablet_role != ""}) then {["armorSync"] call FIELDLINK_FUNC(tablet,request);};
 if ("squad" in (fieldlink_tablet_access select 3) && {(_d getVariable ["page",""]) == "squad"}) then {["squadSync"] call fieldlink_fnc_tablet_request;};
 if ("medic" in (fieldlink_tablet_access select 3) && {(_d getVariable ["page",""]) == "medic"}) then {["medical",[_d getVariable ["medicalSelected",""]]] call fieldlink_fnc_tablet_request;};
 if (fieldlink_tablet_role != "" && {(_d getVariable ["page",""]) == "mysquad"}) then {["mySquad"] call fieldlink_fnc_tablet_request;};
 if (fieldlink_tablet_role != "" && {(_d getVariable ["page",""]) == "uav"}) then {["list"] call FIELDLINK_FUNC(tablet,uavLocal);};
 if (fieldlink_tablet_role != "" && {(_d getVariable ["page",""]) == "cameras"}) then {["cameras",["list",""]] call fieldlink_fnc_tablet_request;};
 if (fieldlink_tablet_role != "") then {["sync"] call fieldlink_fnc_tablet_request;};
},2] call CBA_fnc_addPerFrameHandler;
[{
 if (isNull player || {!alive player} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {fieldlink_tablet_role == ""}) exitWith {};
 private _side = str side group player;
 if (_side != fieldlink_tablet_supportSide) then {fieldlink_tablet_supportSide = _side; fieldlink_tablet_supportClient = []; fieldlink_tablet_supportCursor = 0; fieldlink_tablet_supportMarkers = []; fieldlink_tablet_supportState = [];};
 if (_side != fieldlink_tablet_mailSide) then {
  fieldlink_tablet_mailSide = _side; fieldlink_tablet_mail = []; fieldlink_tablet_mailRead = []; fieldlink_tablet_mailCursor = 0; fieldlink_tablet_directory = [];
 };
 private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
 if (_side != fieldlink_tablet_alertSide) then {fieldlink_tablet_alertSide = _side; fieldlink_tablet_alerts = []; fieldlink_tablet_alertCursor = 0;};
 if (_side != fieldlink_tablet_orderSide) then {fieldlink_tablet_orderSide = _side; fieldlink_tablet_drawingsClient = []; fieldlink_tablet_replay = []; fieldlink_tablet_debrief = false; fieldlink_tablet_ordersClient = []; fieldlink_tablet_orderCursor = 0; fieldlink_tablet_orderReceived = -100;};
 if (!isNull _d && {(_d getVariable ["page",""]) == "bft"}) then {["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},fieldlink_tablet_debrief]] call FIELDLINK_FUNC(tablet,request);};
 ["supportSync",[fieldlink_tablet_supportCursor,!isNull _d && {(_d getVariable ["page",""]) in ["support","jtac","fo"]}]] call FIELDLINK_FUNC(tablet,request);
 ["orderSync",[fieldlink_tablet_orderCursor,!isNull _d && {(_d getVariable ["page",""]) == "orders"}]] call FIELDLINK_FUNC(tablet,request);
 ["alertSync",[fieldlink_tablet_alertCursor]] call fieldlink_fnc_tablet_request;
 ["commandSync",[!isNull _d && {(_d getVariable ["page",""]) == "command"}]] call FIELDLINK_FUNC(tablet,request);
 if (!isNull _d && {(_d getVariable ["page",""]) == "orbat"}) then {["orbatSync",[]] call FIELDLINK_FUNC(tablet,request);};
 ["permissions"] call fieldlink_fnc_tablet_request;
 ["mailSync",[fieldlink_tablet_mailCursor,!isNull _d && {(_d getVariable ["page",""]) == "messages"}]] call fieldlink_fnc_tablet_request;
},3] call CBA_fnc_addPerFrameHandler;

// Register on the local player again after respawn; never use FiredNear,
// which would also report harmless nearby weapon use.
[{
 if (isNull player || {player getVariable ["fieldlink_tablet_fireEvents",false]}) exitWith {};
 player setVariable ["fieldlink_tablet_fireEvents",true];
 player addEventHandler ["Suppressed",{
  params ["_unit","_distance","_shooter","_instigator"];
  private _attacker = if (isNull _instigator) then {effectiveCommander _shooter} else {_instigator};
  [_unit,_attacker] call fieldlink_fnc_tablet_incomingFire;
 }];
 player addEventHandler ["Hit",{
  params ["_unit","_source","_damage","_instigator"];
  if (_damage > 0 && {!isNull _instigator}) then {[_unit,_instigator] call fieldlink_fnc_tablet_incomingFire;};
 }];
},2] call CBA_fnc_addPerFrameHandler;
