#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_control",["_value","[]"]];
if (_mode == "attributeSave") exitWith {_control getVariable ["orbatPlan","[]"]};
if (_mode == "attributeLoad") exitWith {
 _control setVariable ["orbatPlan",_value];private _edit = _control controlsGroupCtrl 100;_edit ctrlShow false;
 private _b = (ctrlParent _control) ctrlCreate ["RscButton",-1,_control];_b ctrlSetPosition ctrlPosition _edit;_b ctrlSetText "EDIT COMPANY ROSTER";_b ctrlCommit 0;
 _b ctrlAddEventHandler ["ButtonClick",{uiNamespace setVariable ["fieldlink_orbatAttribute",ctrlParentControlsGroup (_this select 0)];(ctrlParent (_this select 0)) createDisplay "fieldlink_orbatEditor";}];
};
private _d = _control;
if (_mode == "load") exitWith {
 _d setVariable ["attribute",uiNamespace getVariable ["fieldlink_orbatAttribute",controlNull]];
 private _groups = [];private _used = [];
 // Reserve names without changing the mission until the user accepts the roster.
 {private _n = (_x get3DENAttribute "Name") param [0,""];if (_n != "") then {_used pushBack toLower _n;};} forEach ((all3DENEntities select 0)+(all3DENEntities select 1));
 {
  private _g = _x;
  if (side _g in [west,east,resistance,civilian]) then {
   private _name = (_g get3DENAttribute "Name") param [0,""];
   if (_name == "") then {
    private _base = format ["fieldlink_orbat_group_%1",get3DENEntityID _g];_name = _base;private _n = 0;
    while {toLower _name in _used} do {_n = _n+1;_name = _base+"_"+str _n;};_used pushBack toLower _name;
   };
   _groups pushBack [_name,format ["%1 / %2 / %3 units",groupId _g,name leader _g,count units _g],str side _g,_g];
  };
 } forEach (all3DENEntities select 1);
 _d setVariable ["groups",_groups];
 private _c = _d ctrlCreate ["fieldlink_tablet_browser",17860];_c ctrlSetPosition [safeZoneX+safeZoneW*.08,safeZoneY+safeZoneH*.06,safeZoneW*.84,safeZoneH*.88];_c ctrlCommit 0;
 if (isNil "fieldlink_tablet_browserAction") then {fieldlink_tablet_browserAction = compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";};
 private _page = "PageLoaded";private _dialog = "JSDialog";
 _c ctrlAddEventHandler [_page,{["state",ctrlParent (_this select 0)] call FIELDLINK_FUNC(tablet,orbatEden);}];
 _c ctrlAddEventHandler [_dialog,{
  params ["_c","_confirm","_message"];
  if (count _message < 131072) then {
   private _data = parseSimpleArray _message;
   [_c,_data] spawn {disableSerialization;params ["_c","_data"];uiSleep .001;if (!isNull _c && {count _data == 2} && {(_data select 0) in ["accept","cancel"]}) then {[_data select 0,ctrlParent _c,_data select 1] call FIELDLINK_FUNC(tablet,orbatEden);};};
  };true
 }];
 [_c,["OpenDataAsURL",loadFile "\z\fieldlink\addons\tablet\ui\orbat.html"]] call fieldlink_tablet_browserAction;
 _d displayAddEventHandler ["KeyDown",{params ["_d","_key"];if (_key != 1) exitWith {false};[_d displayCtrl 17860,["ExecJS","requestClose()"]] call fieldlink_tablet_browserAction;true}];
};
if (_mode == "state") exitWith {
 private _data = parseSimpleArray ((_d getVariable "attribute") getVariable ["orbatPlan","[]"]);
 if (_data isEqualTo []) then {_data = [1,"Company","WEST",[]];};
 private _groups = (_d getVariable "groups") apply {_x select [0,3]};
 private _encode = {params ["_a"];if (_a isEqualType "") exitWith {"String.fromCodePoint(..."+str toArray _a+")"};if (_a isEqualType []) exitWith {"["+((_a apply {[_x] call _encode}) joinString ",")+"]"};str _a};
 [_d displayCtrl 17860,["ExecJS","receive("+([[_data,_groups]] call _encode)+");"]] call fieldlink_tablet_browserAction;
};
if (_mode == "cancel") exitWith {_d closeDisplay 2;};
if (_mode == "accept") exitWith {
 private _error = "";
 if (!([_value] call FIELDLINK_FUNC(tablet,orbatValidate))) then {_error = "Check company, platoons and squad assignments. Each group can be used only once.";};
 private _refs = [];
 if (_error == "") then {
  {if ((_x select 4) != "") then {_refs pushBack (_x select 4);};{_refs pushBack (_x select 3);} forEach (_x select 5);} forEach (_value select 3);
  private _groups = _d getVariable "groups";
  if ((_refs findIf {private _ref = _x;(_groups findIf {(_x select 0) == _ref && {(_x select 2) == (_value select 2)} && {!isNull (_x select 3)}}) < 0}) >= 0) then {_error = "An assigned group is missing or belongs to another side. Choose an existing group.";};
  if (_error == "") then {
   {if ((_x select 0) in _refs) then {private _g = _x select 3;if (((_g get3DENAttribute "Name") param [0,""]) == "") then {_g set3DENAttribute ["Name",_x select 0];};};} forEach _groups;
   (_d getVariable "attribute") setVariable ["orbatPlan",str _value];_d closeDisplay 1;
  };
 };
 if (_error != "") then {[_d displayCtrl 17860,["ExecJS","showError(String.fromCodePoint(..."+str toArray _error+"));"]] call fieldlink_tablet_browserAction;};
};
