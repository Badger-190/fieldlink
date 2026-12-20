#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_payload",[],[[]]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
if (!isRemoteExecuted || {remoteExecutedOwner != owner _unit}) exitWith {};
private _loginRequest = _action in ["login","restoreCheck"];
private _owner = owner _unit;
private _reply = {
 params ["_kind","_value"];
 if (_loginRequest) then {
  [{format ["Fieldlink Tablet login response: unit=%1 action=%2 result=%3 detail=%4",netId _unit,_action,_kind,["accepted",_value] select (_kind == "error")]}] call FIELDLINK_FUNC(main,rptLog);
 };
 [_kind,_value] remoteExecCall ["fieldlink_fnc_tablet_response",_owner];
};
if (!alive _unit) exitWith {if (_loginRequest) then {["error","Tablet login failed: your character is not alive."] call _reply;};};
if (_action == "incomingFire") exitWith {
 private _attacker = _payload param [0,objNull,[objNull]];
 if (isNull _attacker || {_attacker == _unit}) exitWith {};
 if (([_unit,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "") && {((items _unit+assignedItems _unit) findIf {_x find "fieldlink_radio_" == 0}) < 0}) exitWith {};
 private _side = side group _unit;
 if (_side getFriend (side group _attacker) >= 0.6) exitWith {};
 if (serverTime-(_unit getVariable ["fieldlink_tablet_contactAt",-10]) < 5) exitWith {};
 _unit setVariable ["fieldlink_tablet_contactAt",serverTime];
 fieldlink_tablet_contacts = fieldlink_tablet_contacts select {!isNull (_x select 0) && {serverTime-(_x select 3) < 60} && {(_x select 0) != _unit}};
 fieldlink_tablet_contacts pushBack [_unit,_side,getPosATL _unit,serverTime,groupId group _unit];
};
if (([_unit,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")) exitWith {
 if (_loginRequest) then {
  private _held = (items _unit+assignedItems _unit) select {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_deviceType") == "Tablet"};
  [{format ["Fieldlink Tablet login unavailable: unit=%1 serverTabletItems=%2 serverInventory=%3",netId _unit,_held,items _unit+assignedItems _unit]}] call FIELDLINK_FUNC(main,rptLog);
  ["error",["Tablet login failed: your tablet is disabled by EMP. Wait for recovery or repair it.","Tablet login failed: the server cannot see a tablet in your inventory. Wait for kit loading to finish, then retry. If it persists, remove and re-equip the tablet."] select (_held isEqualTo [])] call _reply;
 };
};
private _uid = getPlayerUID _unit; if (_uid == "") then {_uid = str owner _unit;};
private _side = side group _unit;
// Release disconnected/dead/changed-side commander claims, even if their UI is closed.
private _expired = [];
{
 _y params ["_person","_savedSide","_role"];
 if (isNull _person || {!alive _person} || {!isPlayer _person} || {side group _person != _savedSide} || {([_person,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}) then {_expired pushBack _x;};
} forEach fieldlink_tablet_sessions;
{fieldlink_tablet_sessions deleteAt _x;} forEach _expired;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
private _rateKey = "fieldlink_tablet_request_"+(if (_action in ["slotSync","orbatSync","orbatUpdate","uav","markerShareTargets","markerShare","commandSync","planGet","planUpload","planPublish","planPhase","announce","announceAck","orgSync","orgUpdate","armorSync","armorApply","armorType","supportSync","supportSend","supportUpdate","supportSpecialty","drawingSync","drawingAdd","drawingUndo","mailSync","mailSend","squadSync","squadApply","mySquad","intel","cameras","permissions","restoreCheck","medical","alertSync","alertRead","mascal","orderSync","orderSend","orderRespond","orderCancel","orderShare"]) then {_action} else {["mutation","sync"] select (_action == "sync")});
if (diag_tickTime - (_unit getVariable [_rateKey,-10]) < 0.15) exitWith {if (_loginRequest) then {["error","Tablet is processing another request. Please try logging in again."] call _reply;};};
_unit setVariable [_rateKey,diag_tickTime];
private _managed = [_unit,_action == "slotSync"] call FIELDLINK_FUNC(tablet,slotProvision);
_session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if (_action == "slotSync") exitWith {};
if (_managed && {_action in ["login","restoreCheck"]}) exitWith {
 if (_session isEqualTo []) exitWith {["error","Configured mission role is occupied."] call _reply;};
 [["login","restoreCheck"] select (_action == "restoreCheck"),[_unit] call FIELDLINK_FUNC(tablet,access)] call _reply;
};
if (_action in ["login","restoreCheck"]) exitWith {
 private _role = _payload param [0,"",[""]];
 private _branch = _payload param [1,"",[""]];
 private _occupied = [_unit,_role] call FIELDLINK_FUNC(tablet,roleOccupied);
 if (_action == "restoreCheck" && {_occupied} && {_branch in ["Infantry","Armor","Air"]}) then {_role = ["Infantryman","Crewman","Pilot"] select (["Infantry","Armor","Air"] find _branch); _occupied = false;};
 private _error = [_role,_branch,_occupied] call fieldlink_fnc_tablet_roleAllowed;
 if (_error != "") exitWith {["error",_error] call _reply;};
 if (_action == "restoreCheck") exitWith {["restoreCheck",[_unit,_role,_branch] call fieldlink_fnc_tablet_access] call _reply;};
 _unit setVariable ["fieldlink_tablet_allUnits",false];
 fieldlink_tablet_sessions set [_uid,[_unit,_side,_role,_branch]];
 ["login",[_unit] call fieldlink_fnc_tablet_access] call _reply;
};
if (_session isEqualTo [] || {(_session select 0) != _unit}) exitWith {["expired",""] call _reply;};
private _role = _session select 2;
if (_action == "uav") exitWith {[_unit,_payload] call FIELDLINK_FUNC(tablet,uavServer);};
if (_action in ["orbatSync","orbatUpdate"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,orbat);};
if (_action in ["markerShareTargets","markerShare","commandSync","planGet","planUpload","planPublish","planPhase","announce","announceAck"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,commander);};
private _access = [_unit] call fieldlink_fnc_tablet_access;
if (_action in ["orgSync","orgUpdate"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,organization);};
if (!(missionNamespace getVariable ["fieldlink_tablet_allowAllUnits",false])) then {_unit setVariable ["fieldlink_tablet_allUnits",false];};
if (_action == "allUnits" && {count _payload == 1} && {(_payload select 0) isEqualType true}) then {_unit setVariable ["fieldlink_tablet_allUnits",(missionNamespace getVariable ["fieldlink_tablet_allowAllUnits",false]) && {_payload select 0}];};
if (_action in ["armorSync","armorApply","armorType"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,armorServer);};
if (_action in ["supportSync","supportSend","supportUpdate","supportSpecialty"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,support);};
if (_action in ["drawingSync","drawingAdd","drawingUndo"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,drawings);};
if (_action == "medical") exitWith {[_unit,_payload] call FIELDLINK_FUNC(tablet,medical);};
if (_action in ["orderSync","orderSend","orderRespond","orderCancel","orderShare"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,orders);};
if (_action in ["alertSync","alertRead","mascal"]) exitWith {[_unit,_action,_payload] call FIELDLINK_FUNC(tablet,alerts);};
if (_action == "permissions") exitWith {["permissions",_access] call _reply;};
if (_action == "cameras") exitWith {[_unit,_payload] call fieldlink_fnc_tablet_cameraServer;};
if (_action == "intel") exitWith {[_unit,_payload] call fieldlink_fnc_tablet_intel;};
if (_action == "mySquad") exitWith {
 if (diag_tickTime-(_unit getVariable ["fieldlink_tablet_mySquadAt",-10]) < 1) exitWith {};
 _unit setVariable ["fieldlink_tablet_mySquadAt",diag_tickTime];
 ["mySquad",[_unit] call fieldlink_fnc_tablet_mySquad] call _reply;
};
if (_action in ["squadSync","squadApply"]) exitWith {
 if (!("squad" in (_access select 3))) exitWith {["error","Leadership assignment permission required."] call _reply;};
 [_unit,_action,_payload] call fieldlink_fnc_tablet_squadServer;
};
if (_action in ["armorSync","armorApply","armorType","supportSync","supportSend","supportUpdate","supportSpecialty","drawingSync","drawingAdd","drawingUndo","mailSync","mailSend"]) exitWith {[_unit,_action,_payload] call fieldlink_fnc_tablet_mail;};
if (_action in ["add","edit","delete"]) then {
 private _canManage = _role == "Battlefield Commander";
 if (_action == "delete") then {
  private _id = _payload param [0,-1,[0]];
  private _i = fieldlink_tablet_markers findIf {(_x select 0) == _id && {(_x select 1) == _side} && {(_x select 6) == _uid || {_canManage}}};
  if (_i >= 0) then {fieldlink_tablet_markers deleteAt _i;} else {["error","Only the author or Commander can delete this marker."] call _reply;};
 };
 if (_action in ["add","edit"]) then {
  private _validated = [_payload,worldSize] call fieldlink_fnc_tablet_markerValidate;
  if (_validated isNotEqualTo []) then {
   _validated params ["_pos","_type","_label","_heading","_size","_id","_revision","_color","_scale"];
    if (_action == "add") then {
     if ({(_x select 1) == _side} count fieldlink_tablet_markers < 512) then {
      fieldlink_tablet_markers pushBack [fieldlink_tablet_nextMarker,_side,_pos,_type,_label,_heading,_uid,name _unit,serverTime,_size,1,_color,_scale,[_uid,_role,[_unit] call FIELDLINK_FUNC(tablet,commandTargets)] call FIELDLINK_FUNC(tablet,markerDefaultAudience)];
      fieldlink_tablet_nextMarker = fieldlink_tablet_nextMarker+1;
     } else {["error","Side marker limit reached. Delete unused markers."] call _reply;};
    } else {
     private _i = fieldlink_tablet_markers findIf {(_x select 0) == _id && {(_x select 1) == _side}};
     if (_i >= 0) then {
      private _old = fieldlink_tablet_markers select _i;
      if (((_old select 6) == _uid || {_canManage}) && {(_old select 10) == _revision}) then {
       fieldlink_tablet_markers set [_i,[_id,_side,_pos,_type,_label,_heading,_old select 6,_old select 7,serverTime,_size,_revision+1,_color,_scale,_old param [13,[]]]];
      } else {["error","Marker changed or belongs to another author. Select it again."] call _reply;};
     };
    };
  } else {["error","Invalid marker. Use a label of at most 64 characters."] call _reply;};
 };
};
if (_action in ["sync","allUnits","add","edit","delete"]) then {
 ["permissions",_access] call _reply;
 private _snapshot = [_unit] call fieldlink_fnc_tablet_snapshot;
 _snapshot set [0,[_unit,_snapshot select 0] call FIELDLINK_FUNC(tablet,extraTracks)];
 _snapshot append [missionNamespace getVariable ["fieldlink_tablet_allowAllUnits",false],_unit getVariable ["fieldlink_tablet_allUnits",false]];
 ["snapshot",_snapshot] call _reply;
};
