#include "..\script_component.hpp"
disableSerialization;
params ["_action",["_value",""]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d) exitWith {};
if (_d getVariable ["busy",false]) exitWith {};
switch (_action) do {
 case "page": {if (_value in ["home","settings"]) then {fieldlink_tablet_branch = fieldlink_tablet_access select 1; fieldlink_tablet_roles = [fieldlink_tablet_branch] call fieldlink_fnc_tablet_branchRoles;}; ["page",_value] call fieldlink_fnc_tablet_ui;};
 case "close": {_d closeDisplay 2;};
 case "pref": {fieldlink_tablet_prefs set [_value,!(fieldlink_tablet_prefs select _value)]; if ((_d getVariable ["page",""]) == "bft" && {_value == 5}) then {["refresh"] call fieldlink_fnc_tablet_ui;} else {["prefs"] call fieldlink_fnc_tablet_web;};};
 case "save": {
  private _profile = [[2,fieldlink_tablet_role,fieldlink_tablet_prefs,fieldlink_tablet_access select 1,fieldlink_tablet_access select 3]] call fieldlink_fnc_tablet_profile;
  profileNamespace setVariable ["fieldlink_tablet_profile",_profile];
  profileNamespace setVariable ["fieldlink_tablet_squadProfile_"+fieldlink_tablet_role,[fieldlink_tablet_squadDraft] call fieldlink_fnc_tablet_squadValidate]; saveProfileNamespace;
  ["status","Role and tablet settings saved."] call fieldlink_fnc_tablet_web;
 };
 case "restore": {
  private _profile = [profileNamespace getVariable ["fieldlink_tablet_profile",[]]] call fieldlink_fnc_tablet_profile;
  if (_profile isEqualTo []) exitWith {["status","No valid saved tablet profile found."] call fieldlink_fnc_tablet_web;};
  _d setVariable ["restoreProfile",_profile];
  ["restoreCheck",[_profile select 1,_profile select 3]] call fieldlink_fnc_tablet_request;
  ["status","Checking saved role and permissions..."] call fieldlink_fnc_tablet_web;
 };
 case "branch": {
  if (!(_value in ["Infantry","Armor","Air"])) exitWith {};
  fieldlink_tablet_branch = _value;
  fieldlink_tablet_roles = [_value] call fieldlink_fnc_tablet_branchRoles;
  ["page","login"] call fieldlink_fnc_tablet_ui;
 };
 case "restoreContinue": {
  private _profile = _d getVariable ["restoreProfile",[]];
  if (_profile isEqualTo []) exitWith {};
  _d setVariable ["restore",true]; _d setVariable ["restorePrefs",_profile select 2];
  private _login = _d getVariable ["restoreLogin",[_profile select 1,_profile select 3]];
  fieldlink_tablet_branch = _login select 1;
  fieldlink_tablet_roles = [fieldlink_tablet_branch] call fieldlink_fnc_tablet_branchRoles;
  ["login",_login select 0] call fieldlink_fnc_tablet_action;
 };
 case "login": {
  private _role = _value;
  
  if (_role == "") exitWith {};
  _d setVariable ["busy",true];
  [_d,_role,fieldlink_tablet_branch] spawn {
   disableSerialization; params ["_d","_role","_branch"];
   for "_i" from 1 to 8 do {
    if (isNull _d) exitWith {};
    ["status","Password: "+("********" select [0,_i])] call fieldlink_fnc_tablet_web; uiSleep .09;
   };
   if (isNull _d) exitWith {};
   ["status","Checking role availability..."] call fieldlink_fnc_tablet_web;
   ["login",[_role,_branch]] call fieldlink_fnc_tablet_request;
   uiSleep 5;
   if (!isNull _d && {_d getVariable ["busy",false]}) then {
    _d setVariable ["busy",false]; ["status","No server reply. Try again."] call fieldlink_fnc_tablet_web;
   };
  };
 };
 case "centre": {
  private _m = _d displayCtrl 17810; if (!isNull _m) then {_m ctrlMapAnimAdd [.15,ctrlMapScale _m,getPosATL player]; ctrlMapAnimCommit _m;};
 };
 case "zoomIn";
 case "zoomOut": {
  private _m = _d displayCtrl 17810;
  if (!isNull _m) then {
   private _r = ctrlPosition _m; private _centre = _m ctrlMapScreenToWorld [(_r select 0)+(_r select 2)/2,(_r select 1)+(_r select 3)/2];
   _m ctrlMapAnimAdd [.1,(ctrlMapScale _m)*([1.35,.74] select (_action == "zoomIn")),_centre]; ctrlMapAnimCommit _m;
  };
 };
 case "edit": {["edit"] call fieldlink_fnc_tablet_marker;};
 case "delete": {
  private _id = _d getVariable ["selected",-1]; if (_id >= 0) then {["delete",[_id]] call fieldlink_fnc_tablet_request;};
 };
};
