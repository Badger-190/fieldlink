#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_control",["_value","[]"]];
if (_mode == "attributeSave") exitWith {_control getVariable ["slotPlan","[]"]};
if (_mode == "attributeLoad") exitWith {
 _control setVariable ["slotPlan",_value];private _edit=_control controlsGroupCtrl 100;_edit ctrlShow false;
 private _b=(ctrlParent _control) ctrlCreate ["RscButton",-1,_control];_b ctrlSetPosition ctrlPosition _edit;_b ctrlSetText "EDIT SQUAD SLOTS AND RADIOS";_b ctrlCommit 0;
 _b ctrlAddEventHandler ["ButtonClick",{uiNamespace setVariable ["fieldlink_slotAttribute",ctrlParentControlsGroup (_this select 0)];(ctrlParent (_this select 0)) createDisplay "fieldlink_slotEditor";}];
};
private _d=_control;
if (_mode == "load") exitWith {
 _d setVariable ["attribute",uiNamespace getVariable ["fieldlink_slotAttribute",controlNull]];
 private _used=[];private _entities=(all3DENEntities select 0)+(all3DENEntities select 1);private _bindings=[];
 {private _n=(_x get3DENAttribute "Name") param [0,""];if (_n != "") then {_used pushBack toLower _n;};} forEach _entities;
 private _nameFor={
  params ["_entity"];private _n=(_entity get3DENAttribute "Name") param [0,""];
  if (_n == "") then {private _base=format ["fieldlink_slot_%1",get3DENEntityID _entity];_n=_base;private _i=0;while {toLower _n in _used} do {_i=_i+1;_n=_base+"_"+str _i;};_used pushBack toLower _n;};
  _bindings pushBack [_n,_entity];_n
 };
 private _groups=[];
 {private _g=_x;if (side _g in [west,east,resistance,civilian]) then {
  private _ref=[_g] call _nameFor;
  private _members=(units _g) apply {private _ref=[_x] call _nameFor;[_ref,format ["%1 / %2",name _x,getText (configOf _x >> "displayName")],_x == leader _g]};
  _groups pushBack [_ref,groupId _g+" / "+str side _g,_members,str side _g,_g];
 };} forEach (all3DENEntities select 1);
 _d setVariable ["groups",_groups];_d setVariable ["bindings",_bindings];
 private _selected=(get3DENSelected "logic") select {typeOf _x == "fieldlink_squadManagerModule"};private _syncGroup="";
 if (count _selected == 1) then {
  private _links=(get3DENConnections (_selected select 0)) select {(_x select 0) == "Sync" && {(_x select 1) isEqualType objNull} && {(_x select 1) isKindOf "CAManBase"}};
  if (_links isNotEqualTo []) then {private _g=group (_links select 0 select 1);private _at=_groups findIf {(_x select 4) == _g};if (_at >= 0) then {_syncGroup=_groups select _at select 0;};};
 };
 _d setVariable ["syncGroup",_syncGroup];
 private _c=_d ctrlCreate ["fieldlink_tablet_browser",17861];_c ctrlSetPosition [safeZoneX+safeZoneW*.04,safeZoneY+safeZoneH*.04,safeZoneW*.92,safeZoneH*.92];_c ctrlCommit 0;
 if (isNil "fieldlink_tablet_browserAction") then {fieldlink_tablet_browserAction=compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";};
 private _page="PageLoaded";private _dialog="JSDialog";
 _c ctrlAddEventHandler [_page,{["state",ctrlParent (_this select 0)] call FIELDLINK_FUNC(tablet,slotEden);}];
 _c ctrlAddEventHandler [_dialog,{
  params ["_c","_confirm","_message"];
  if (count _message < 131072) then {private _data=parseSimpleArray _message;[_c,_data] spawn {disableSerialization;params ["_c","_data"];uiSleep .001;if (!isNull _c && {count _data == 2} && {(_data select 0) in ["accept","cancel"]}) then {[_data select 0,ctrlParent _c,_data select 1] call FIELDLINK_FUNC(tablet,slotEden);};};};true
 }];
 [_c,["OpenDataAsURL",loadFile "\z\fieldlink\addons\tablet\ui\slots.html"]] call fieldlink_tablet_browserAction;
 _d displayAddEventHandler ["KeyDown",{params ["_d","_key"];if (_key != 1) exitWith {false};[_d displayCtrl 17861,["ExecJS","requestClose()"]] call fieldlink_tablet_browserAction;true}];
};
if (_mode == "state") exitWith {
 private _plan=parseSimpleArray ((_d getVariable "attribute") getVariable ["slotPlan","[]"]);
 private _data=[_plan,(_d getVariable "groups") apply {_x select [0,4]},["Infantry","Armor","Air"] apply {[_x] call FIELDLINK_FUNC(tablet,branchRoles)},_d getVariable ["syncGroup",""]];
 private _encode={params ["_a"];if (_a isEqualType "") exitWith {"String.fromCodePoint(..."+str toArray _a+")"};if (_a isEqualType []) exitWith {"["+((_a apply {[_x] call _encode}) joinString ",")+"]"};str _a};
 [_d displayCtrl 17861,["ExecJS","receive("+([_data] call _encode)+");"]] call fieldlink_tablet_browserAction;
};
if (_mode == "cancel") exitWith {_d closeDisplay 2;};
if (_mode == "accept") exitWith {
 private _error="";
 if (!([_value] call FIELDLINK_FUNC(tablet,slotValidate))) then {_error="Check slot roles, group references, and radio frequencies/codes. SR: 100-512; LR: 30-99.9. Codes: four digits or blank.";};
 if (_error == "") then {
  private _groups=_d getVariable "groups";private _at=_groups findIf {(_x select 0) == (_value select 1)};
  if (_at < 0) then {_error="Select an existing mission group.";} else {
   private _g=_groups select _at select 4;private _refs=(_value select 3) apply {_x select 0};private _bindings=_d getVariable "bindings";
   if (isNull _g || {(_refs findIf {private _ref=_x;(_bindings findIf {(_x select 0) == _ref && {(_x select 1) isEqualType objNull} && {!isNull (_x select 1)} && {group (_x select 1) == _g}}) < 0}) >= 0}) then {_error="A configured slot is missing or no longer belongs to this group. Reopen the editor.";} else {
    _refs pushBack (_value select 1);
    {if ((_x select 0) in _refs) then {private _e=_x select 1;if (((_e get3DENAttribute "Name") param [0,""]) == "") then {_e set3DENAttribute ["Name",_x select 0];};};} forEach _bindings;
    (_d getVariable "attribute") setVariable ["slotPlan",str _value];_d closeDisplay 1;
   };
  };
 };
 if (_error != "") then {[_d displayCtrl 17861,["ExecJS","showError(String.fromCodePoint(..."+str toArray _error+"));"]] call fieldlink_tablet_browserAction;};
};
