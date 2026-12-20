#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_kind","_data"];
disableSerialization;
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
private _slotNotice = "";
if (_kind == "slotAssignment" && {(_data select 0) != player || {!alive player} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}}) exitWith {};
if (_kind == "slotAssignment") then {
 _data params ["_unit","_access","_token","_notice"];
 fieldlink_tablet_missionSlot = _token;
 _slotNotice = _notice;
 _kind = if (_access isEqualTo []) then {"expired"} else {
  ["permissions","login"] select (fieldlink_tablet_role != (_access select 0) || {fieldlink_tablet_branch != (_access select 1)} || {fieldlink_tablet_sessionPlayer != player})
 };
 _data = _access;
};
switch (_kind) do {
 case "orbatState": {if ((_data param [1,""]) == getPlayerUID player && {(_data param [6,""]) == str side group player}) then {["orbat",_data] call FIELDLINK_FUNC(tablet,web);};};
 case "markerShareTargets": {
  if (!isNull _d && {(_d getVariable ["page",""]) == "bft"} && {((_d getVariable ["markerPayload",[]]) param [5,-1]) == (_data select 0)} && {(_d getVariable ["markerControls",[]]) isNotEqualTo []}) then {
   _d setVariable ["markerShareTargets",_data select 1];
   _d setVariable ["markerSharePage",0];
   ["show","share"] call FIELDLINK_FUNC(tablet,markerMenu);
  };
 };
 case "uavList";
 case "uavResult": {[_kind,_data] call FIELDLINK_FUNC(tablet,uavResponse);};
 case "commandState": {
  _data params ["_uid","_side","_role"];
  if (_uid != getPlayerUID player || {_side != str side group player} || {_role != fieldlink_tablet_role}) exitWith {};
  {if ((_data select _x) isEqualType true) then {_data set [_x,fieldlink_tablet_opsState param [_x,[]]];};} forEach [3,5,6];
  fieldlink_tablet_opsState = _data;
  private _own = (_data select 3) select {(_x select 0) == str side group player+":"+getPlayerUID player};
  if (_own isNotEqualTo []) then {fieldlink_tablet_opsDraftRevision = _own select 0 select 2;};
  private _sel = fieldlink_tablet_opsSelection; private _entry = (_data select 3) select {(_x select 0) == (_sel select 0)};
  if (_entry isNotEqualTo []) then {
   private _cached = fieldlink_tablet_opsCache getOrDefault [_sel select 0,[]];
   if ((_cached param [0,-1]) != (_entry select 0 select 2)) then {
    fieldlink_tablet_opsArmed = false; _sel set [2,(_sel select 2) min ((count (_entry select 0 select 5)-1) max 0)];
    ["planGet",[_sel select 0,false]] call FIELDLINK_FUNC(tablet,request);
   };
  };
  ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
 };
 case "planSaved": {
  if ((fieldlink_tablet_opsUpload param [0,""]) == _data) then {
   fieldlink_tablet_opsSavedSignature = fieldlink_tablet_opsUpload select 1; fieldlink_tablet_opsBusy = false;
   ["status","Private draft saved. Publish separately to share it."] call FIELDLINK_FUNC(tablet,web); ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
  };
 };
 case "commandResult": {
  fieldlink_tablet_opsBusy = false;
  ["status",_data] call FIELDLINK_FUNC(tablet,web);
  ["commandSync",[!isNull _d && {(_d getVariable ["page",""]) == "command"}]] call FIELDLINK_FUNC(tablet,request);
  ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
 };
 case "planChunk": {
  _data params ["_uid","_side","_id","_draft","_revision","_ticket","_index","_total","_text"];
  if (_draft && {_d getVariable ["planner",false]}) exitWith {};
  if (_uid != getPlayerUID player || {_side != str side group player} || {fieldlink_tablet_role == ""} || {_draft && {fieldlink_tablet_role != "Battlefield Commander"}}) exitWith {};
  if (_total < 1 || {_total > 30} || {_index < 0 || {_index >= _total}}) exitWith {};
  private _bufferKey = _id+str _draft;
  private _buffer = fieldlink_tablet_opsIncoming getOrDefault [_bufferKey,[]];
  if (_index == 0) then {_buffer = [_ticket,[]];fieldlink_tablet_opsIncoming set [_bufferKey,_buffer];};
  if (_buffer isEqualTo [] || {(_buffer select 0) != _ticket} || {count (_buffer select 1) != _index}) exitWith {};
  (_buffer select 1) pushBack _text;
  if (count (_buffer select 1) != _total) exitWith {};
  private _plan = parseSimpleArray ((_buffer select 1) joinString ""); fieldlink_tablet_opsIncoming deleteAt _bufferKey;
  if (!([_plan,worldSize] call FIELDLINK_FUNC(tablet,opsValidate))) exitWith {};
  if (_draft) then {fieldlink_tablet_opsSavedSignature = str _plan; fieldlink_tablet_opsDraft = _plan; fieldlink_tablet_opsDraftLoaded = true; fieldlink_tablet_opsDraftRevision = _revision;} else {fieldlink_tablet_opsCache set [_id,[_revision,_plan]];};
  if (!isNull _d && {!_draft}) then {
   private _locate = _d getVariable ["opsLocate",[]];
   if (_locate isNotEqualTo [] && {(_locate select 0) == _id}) then {
    private _i = _locate select 2;
    if (_i >= 0 && {_i < count (_plan select 3)}) then {["status",(_plan select 3 select _i select 0)+": "+(_plan select 3 select _i select 1)] call FIELDLINK_FUNC(tablet,web); private _r = _plan select 3 select _i select 2; private _m = _d getVariable ["mapControl",controlNull];
     if (!isNull _m) then {_m ctrlMapAnimAdd [.1,(["span",_r] call FIELDLINK_FUNC(tablet,opsArea))/worldSize*1.4,(["center",_r] call FIELDLINK_FUNC(tablet,opsArea))];ctrlMapAnimCommit _m;};
    }; _d setVariable ["opsLocate",[]];
   };
  };
  ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
 };

 case "organization": {if ((_data select 0) == getPlayerUID player && {(_data select 1) == str side group player} && {(_data select 2) == fieldlink_tablet_role}) then {["organization",_data] call FIELDLINK_FUNC(tablet,web);};};
 case "orgApplied": {if (!isNull _d) then {_d setVariable ["airSubmission",["",""]];}; ["orgApplied",[]] call FIELDLINK_FUNC(tablet,web); ["status",_data] call FIELDLINK_FUNC(tablet,web);};
 case "armor": {
  if ((_data select 0) == getPlayerUID player && {(_data select 1) == str side group player} && {(_data select 2) == fieldlink_tablet_role}) then {["armor",_data] call FIELDLINK_FUNC(tablet,web);};
 };
 case "armorResult": {["armorApplied",[]] call FIELDLINK_FUNC(tablet,web); ["status",_data] call FIELDLINK_FUNC(tablet,web); ["armorSync"] call FIELDLINK_FUNC(tablet,request);};
 case "support": {
  _data params ["_uid","_side","_rows","_ids","_types","_providers","_specialty","_approvals","_realism","_split","_more","_directory"];
  if (_uid != getPlayerUID player || {_side != str side group player} || {fieldlink_tablet_role == ""}) exitWith {};
  if (_side != fieldlink_tablet_supportSide) then {fieldlink_tablet_supportClient = []; fieldlink_tablet_supportCursor = 0; fieldlink_tablet_supportMarkers = []; fieldlink_tablet_supportSide = _side;};
  fieldlink_tablet_supportClient = fieldlink_tablet_supportClient select {(_x select 0) in _ids};
  {private _r = _x; private _i = fieldlink_tablet_supportClient findIf {(_x select 0) == (_r select 0)};
   if (_i < 0) then {fieldlink_tablet_supportClient pushBack _r;} else {fieldlink_tablet_supportClient set [_i,_r];};
   fieldlink_tablet_supportCursor = fieldlink_tablet_supportCursor max (_r select 11);
  } forEach _rows;
  fieldlink_tablet_supportReceived = diag_tickTime;
  if (_directory || {fieldlink_tablet_supportState isEqualTo []}) then {fieldlink_tablet_supportState = [_types,_providers,_specialty,_approvals,_realism,_split];} else {fieldlink_tablet_supportState set [0,_types]; fieldlink_tablet_supportState set [2,_specialty]; fieldlink_tablet_supportState set [4,_realism]; fieldlink_tablet_supportState set [5,_split];};
  if (_more) then {[] spawn {uiSleep .3; ["supportSync",[fieldlink_tablet_supportCursor,false]] call FIELDLINK_FUNC(tablet,request);};};
  ["support"] call FIELDLINK_FUNC(tablet,web);
 };
 case "supportSent": {if (!isNull _d) then {_d setVariable ["supportDraft",[]]; _d setVariable ["supportToken",""]; _d setVariable ["supportOpen",_data];}; ["supportReset"] call FIELDLINK_FUNC(tablet,web); ["supportSync",[fieldlink_tablet_supportCursor,true]] call FIELDLINK_FUNC(tablet,request);};
 case "supportResult": {if (_data isEqualType "") then {["status",_data] call FIELDLINK_FUNC(tablet,web);}; ["supportSync",[fieldlink_tablet_supportCursor,true]] call FIELDLINK_FUNC(tablet,request);};
 case "supportError": {["status",_data] call FIELDLINK_FUNC(tablet,web);};
 case "drawings": {
  _data params ["_side","_group","_rows","_ids",["_more",false],["_debrief",false]];
  if (_side != str side group player || {_group != group player} || {fieldlink_tablet_role == ""}) exitWith {};
  if (_debrief != fieldlink_tablet_debrief) exitWith {};
  fieldlink_tablet_drawingGroup = _group; fieldlink_tablet_drawingReceived = diag_tickTime;
  fieldlink_tablet_drawingsClient = fieldlink_tablet_drawingsClient select {(_x select 0) in _ids};
  {private _row = _x; if ((fieldlink_tablet_drawingsClient findIf {(_x select 0) == (_row select 0)}) < 0) then {fieldlink_tablet_drawingsClient pushBack _row;};} forEach _rows;
  if (_more) then {[] spawn {uiSleep .3; ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},fieldlink_tablet_debrief]] call FIELDLINK_FUNC(tablet,request);};};
 };
 case "drawingError": {["status",_data] call FIELDLINK_FUNC(tablet,web);};
 case "orders": {
  _data params ["_uid","_side","_rows","_ids","_mode","_targets","_directory",["_more",false]];
  if (_uid != getPlayerUID player || {_side != str side group player} || {fieldlink_tablet_role == ""}) exitWith {};
  if (_side != fieldlink_tablet_orderSide) then {fieldlink_tablet_orderSide = _side; fieldlink_tablet_ordersClient = []; fieldlink_tablet_orderCursor = 0;};
  fieldlink_tablet_ordersClient = fieldlink_tablet_ordersClient select {(_x select 0) in _ids};
  {private _row = _x; private _i = fieldlink_tablet_ordersClient findIf {(_x select 0) == (_row select 0)};
   if (_i < 0) then {fieldlink_tablet_ordersClient pushBack _row;} else {if ((_row select 10) > (fieldlink_tablet_ordersClient select _i select 10)) then {fieldlink_tablet_ordersClient set [_i,_row];};};
   fieldlink_tablet_orderCursor = fieldlink_tablet_orderCursor max (_row select 10);
  } forEach _rows;
  if (_more) then {[] spawn {uiSleep .3; ["orderSync",[fieldlink_tablet_orderCursor,false]] call FIELDLINK_FUNC(tablet,request);};};
  fieldlink_tablet_orderReceived = diag_tickTime;
  if (_directory) then {fieldlink_tablet_orderTargets = _targets; fieldlink_tablet_orderMode = _mode;};
  ["orders"] call FIELDLINK_FUNC(tablet,web);
 };
 case "orderSent": {
  if (!isNull _d && {(_d getVariable ["orderPending",""]) == (_data select 0)}) then {
   _d setVariable ["orderPending",""]; _d setVariable ["orderDrawings",[]]; _d setVariable ["orderDraft",["Move","",[],[]]]; _d setVariable ["orderOpen",_data select 1];
   ["orderReset"] call FIELDLINK_FUNC(tablet,web); ["status","Order sent."] call FIELDLINK_FUNC(tablet,web);
   ["orderSync",[fieldlink_tablet_orderCursor,true]] call FIELDLINK_FUNC(tablet,request);
  };
 };
 case "orderError": {if (!isNull _d) then {_d setVariable ["orderPending",""]; ["orders"] call FIELDLINK_FUNC(tablet,web); ["status",_data] call FIELDLINK_FUNC(tablet,web);};};
 case "orderResult": {["orderSync",[fieldlink_tablet_orderCursor,true]] call FIELDLINK_FUNC(tablet,request);};

 case "medicalRoster": {
  if (isNull _d || {(_d getVariable ["page",""]) != "medic"} || {!("medic" in (fieldlink_tablet_access select 3))}) exitWith {};
  _data params ["_ticket","_group","_rows"];
  _d setVariable ["medicalTicket",_ticket];
  private _previous = _d getVariable ["medicalRows",[]];
  {private _row = _x; private _i = _previous findIf {(_x select 0) == (_row select 0)}; if (_i >= 0) then {_row set [3,_previous select _i select 3]; _row set [4,_previous select _i select 4];};} forEach _rows;
  _d setVariable ["medicalRows",_rows]; _d setVariable ["medicalGroup",_group];
  ["medical"] call FIELDLINK_FUNC(tablet,web);
 };
 case "medicalRows": {
  if (isNull _d || {(_d getVariable ["page",""]) != "medic"} || {!("medic" in (fieldlink_tablet_access select 3))} || {(_d getVariable ["medicalTicket",-1]) != (_data select 0)}) exitWith {};
  private _rows = _d getVariable ["medicalRows",[]];
  {private _row = _x; private _i = _rows findIf {(_x select 0) == (_row select 0)}; if (_i >= 0) then {_rows set [_i,_row];};} forEach (_data select 1);
  _d setVariable ["medicalRows",_rows]; ["medical"] call FIELDLINK_FUNC(tablet,web);
 };
 case "alerts": {
  _data params ["_uid","_side","_rows"];
  if (_uid != getPlayerUID player || {_side != str side group player} || {fieldlink_tablet_role == ""}) exitWith {};
  if (_side != fieldlink_tablet_alertSide) then {fieldlink_tablet_alertSide = _side; fieldlink_tablet_alerts = []; fieldlink_tablet_alertCursor = 0;};
  private _sound = "";
  {
   private _row = _x;
   if ((fieldlink_tablet_alerts findIf {(_x select 0) == (_row select 0)}) < 0) then {
    fieldlink_tablet_alerts pushBack _row;
    if (!(_row select 8) && {(_row select 2) > fieldlink_tablet_alertAfter}) then {if ((_row select 7) == "MASCAL") then {_sound = "mascal";} else {if (_sound == "") then {_sound = "command";};};};
   };
   fieldlink_tablet_alertCursor = fieldlink_tablet_alertCursor max (_row select 0);
  } forEach _rows;
  if (count fieldlink_tablet_alerts > 100) then {fieldlink_tablet_alerts deleteRange [0,count fieldlink_tablet_alerts-100];};
  if (_sound != "" && {alive player} && {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {[_sound] call FIELDLINK_FUNC(tablet,notification);};
  ["alerts"] call FIELDLINK_FUNC(tablet,web);
 };

 case "cameras": {["cameras",_data] call fieldlink_fnc_tablet_web;};
 case "camera": {
  if (!isNull _d && {(_d getVariable ["page",""]) == "cameras"} && {(_d getVariable ["cameraRequested",""]) == (_data select 0)}) then {["start",_data select 1] call fieldlink_fnc_tablet_camera;};
 };
 case "intel": {["response",_data] call fieldlink_fnc_tablet_intelLocal;};
 case "mySquad": {if (!isNull _d && {(_d getVariable ["page",""]) == "mysquad"}) then {_d setVariable ["mySquad",_data]; ["mySquad",_data] call fieldlink_fnc_tablet_web;};};
 case "squadDirectory": {fieldlink_tablet_squadDirectory = _data; ["squadDirectory"] call fieldlink_fnc_tablet_web;};
 case "squadApplied": {
  fieldlink_tablet_squadDraft = _data select 0;
  if (!isNull _d) then {_d setVariable ["busy",false]; ["squad"] call fieldlink_fnc_tablet_web; ["status",_data select 1] call fieldlink_fnc_tablet_web;};
 };

 case "mail": {
  _data params ["_rows","_directory","_uid","_side"];
  if (_uid != getPlayerUID player || {_side != str side group player}) exitWith {};
  if (fieldlink_tablet_mailSide != _side) then {fieldlink_tablet_mail = []; fieldlink_tablet_mailRead = []; fieldlink_tablet_mailCursor = 0; fieldlink_tablet_mailSide = _side;};
  private _newIncoming = false;
  {
   private _row = _x;
   if ((fieldlink_tablet_mail findIf {(_x select 0) == (_row select 0)}) < 0) then {fieldlink_tablet_mail pushBack _row; if ((_row select 4) != _uid && {(_row select 6) > fieldlink_tablet_mailAlertAfter}) then {_newIncoming = true;};};
   fieldlink_tablet_mailCursor = fieldlink_tablet_mailCursor max (_row select 0);
  } forEach _rows;
  if (_newIncoming && {alive player} && {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")} && {diag_tickTime-fieldlink_tablet_mailSoundAt >= 2}) then {["message"] call fieldlink_fnc_tablet_notification; fieldlink_tablet_mailSoundAt = diag_tickTime;};
  if (count fieldlink_tablet_mail > 100) then {fieldlink_tablet_mail deleteRange [0,count fieldlink_tablet_mail-100];};
  private _ids = fieldlink_tablet_mail apply {_x select 0};
  fieldlink_tablet_mailRead = fieldlink_tablet_mailRead select {_x in _ids};
  if (_directory isNotEqualTo []) then {fieldlink_tablet_directory = _directory;};
  ["mail"] call fieldlink_fnc_tablet_web;
 };
 case "mailSent": {
  if (!isNull _d && {(_d getVariable ["mailPending",""]) == _data}) then {
   _d setVariable ["mailPending",""]; ["mailResult",true] call fieldlink_fnc_tablet_web;
   ["status","Message sent."] call fieldlink_fnc_tablet_web;
  };
 };
 case "mailError": {
  if (!isNull _d) then {_d setVariable ["mailPending",""]; ["mailResult",false] call fieldlink_fnc_tablet_web; ["status",_data] call fieldlink_fnc_tablet_web;};
 };

 case "restoreCheck": {
  if (isNull _d) exitWith {};
  private _profile = _d getVariable ["restoreProfile",[]];
  if (_profile isEqualTo []) exitWith {};
  private _expected = +(_profile select 4);
  {_expected pushBackUnique _x;} forEach (_profile select 2 select 0);
  private _missing = _expected select {!(_x in (_data select 3))};
  if ((_profile select 1) != (_data select 0)) then {_missing pushBack ("role:"+(_profile select 1));};
  _d setVariable ["restoreLogin",[_data select 0,_data select 1]];
  _d setVariable ["missingPermissions",_missing];
  if (_missing isEqualTo []) then {["restoreContinue"] call fieldlink_fnc_tablet_action;} else {["page","restore"] call fieldlink_fnc_tablet_ui;};
 };
 case "permissions": {
  private _changed = fieldlink_tablet_access isNotEqualTo _data;
  fieldlink_tablet_access = _data;
  if (_changed) then {
   fieldlink_tablet_orderTargets = []; fieldlink_tablet_orderMode = ""; ["orders"] call FIELDLINK_FUNC(tablet,web);
   if (!isNull _d) then {_d setVariable ["medicalRows",[]]; _d setVariable ["medicalTicket",-1]; _d setVariable ["medicalSelected",""]; _d setVariable ["medicalPosition",[]]; if ((_d getVariable ["page",""]) == "medic") then {["medical"] call FIELDLINK_FUNC(tablet,web);};};
   fieldlink_tablet_data = [[],[],[]]; fieldlink_tablet_received = -100;
   if (!isNull _d) then {
    private _page = _d getVariable ["page",""];
    if (!(_page in ["branch","login","restore"]) && {!(_page in (_data select 3))}) then {["page","home"] call fieldlink_fnc_tablet_ui; ["status","Assignment changed. Restricted access removed."] call fieldlink_fnc_tablet_web;} else {
     if (_page in ["home","settings"]) then {["refresh"] call fieldlink_fnc_tablet_ui;};
    };
   };
  };
 };
 case "snapshot": {fieldlink_tablet_allUnitsState = [_data param [3,false],_data param [4,false]]; ["allUnits"] call FIELDLINK_FUNC(tablet,web); fieldlink_tablet_data = _data; fieldlink_tablet_received = diag_tickTime;};
 case "expired": {
  fieldlink_tablet_role = ""; fieldlink_tablet_access = ["","","Infantryman",[],""]; fieldlink_tablet_data = [[],[],[]];
  if (!isNull _d) then {["page","branch"] call fieldlink_fnc_tablet_ui;};
 };
 case "error": {
  if (!isNull _d) then {
   _d setVariable ["busy",false]; ["status",_data] call fieldlink_fnc_tablet_web;
  };
 };
 case "login": {
  fieldlink_tablet_allUnitsState = [false,false];
  private _previousRole = fieldlink_tablet_role;
  fieldlink_tablet_access = _data;
  fieldlink_tablet_sessionPlayer = player; fieldlink_tablet_sessionSide = side group player;
  fieldlink_tablet_role = _data select 0;
  fieldlink_tablet_supportClient = []; fieldlink_tablet_supportCursor = 0; fieldlink_tablet_supportMarkers = []; fieldlink_tablet_supportState = [];
  fieldlink_tablet_ordersClient = []; fieldlink_tablet_orderCursor = 0; fieldlink_tablet_orderTargets = []; fieldlink_tablet_orderMode = "";
  fieldlink_tablet_branch = _data select 1;
  fieldlink_tablet_roles = [fieldlink_tablet_branch] call fieldlink_fnc_tablet_branchRoles;
  fieldlink_tablet_data = [[],[],[]]; fieldlink_tablet_received = -100;
  if (!isNull _d) then {
   _d setVariable ["busy",false];
   if (_d getVariable ["restore",false]) then {
    fieldlink_tablet_prefs = _d getVariable ["restorePrefs",fieldlink_tablet_prefs];
    _d setVariable ["restore",false];

   };
   if (_previousRole != fieldlink_tablet_role || {_d getVariable ["restoreProfile",[]] isNotEqualTo []}) then {
    private _legacy = if (fieldlink_tablet_role == "Squad Leader") then {(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_tablet_squadProfile",[]]} else {[]};
    private _saved = [(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_tablet_squadProfile_"+fieldlink_tablet_role,_legacy]] call fieldlink_fnc_tablet_squadValidate;
    if (_saved isEqualTo []) then {_saved = ["",["RED","BLUE"],[[["","",false,false],["","",false,false],["","",false,false],["","",false,false]],[["","",false,false],["","",false,false],["","",false,false],["","",false,false]]]];};
    fieldlink_tablet_squadDraft = _saved;
   };
   _d setVariable ["restoreProfile",[]];
   ["page","home"] call fieldlink_fnc_tablet_ui;
  };
 };
};

if (_slotNotice != "" && {!isNull _d}) then {["status",_slotNotice] call FIELDLINK_FUNC(tablet,web);};
