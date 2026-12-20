#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_control",["_value",""]];
if (_mode == "zeusResponse") exitWith {
 _control params ["_target","_band","_plan","_rows","_revision","_message","_saved","_action"];
 if (isNull getAssignedCuratorLogic player) exitWith {};
 private _d = findDisplay 17810;
 if (_action == "worldSave") exitWith {
  if (!isNull _d && {(_d getVariable ["target",objNull]) == _target}) then {
   if (_saved) then {_d closeDisplay 1;} else {(_d displayCtrl 17814) ctrlSetText _message;};
  };
 };
 if (!isNull _d || {isNull findDisplay 312}) exitWith {};
 uiNamespace setVariable ["fieldlink_worldZeusData",_control];
 (findDisplay 312) createDisplay "fieldlink_worldRadioDialog";
};
if (_mode == "attributeSave") exitWith {_control getVariable ["plan","[]"]};
if (_mode == "attributeLoad") exitWith {
 _control setVariable ["plan",_value];private _edit = _control controlsGroupCtrl 100;_edit ctrlShow false;
 private _button = (ctrlParent _control) ctrlCreate ["RscButton",-1,_control];_button ctrlSetPosition ctrlPosition _edit;_button ctrlSetText "CONFIGURE FIXED RADIO";_button ctrlCommit 0;
 _button ctrlAddEventHandler ["ButtonClick",{["open",ctrlParentControlsGroup (_this select 0)] call FIELDLINK_FUNC(radios,worldEden);}];
};
if (_mode == "open") exitWith {uiNamespace setVariable ["fieldlink_worldZeusData",[]];uiNamespace setVariable ["fieldlink_worldAttribute",_control];(ctrlParent _control) createDisplay "fieldlink_worldRadioDialog";};
private _d = _control;
if (_mode == "load") exitWith {
 private _zeusData = uiNamespace getVariable ["fieldlink_worldZeusData",[]];
 uiNamespace setVariable ["fieldlink_worldZeusData",[]];
 private _zeus = !is3DEN && {_zeusData isNotEqualTo []};
 _d setVariable ["zeus",_zeus];
 private _plan = [];private _band = 0;
 if (_zeus) then {
  _d setVariable ["target",_zeusData select 0];_d setVariable ["revision",_zeusData select 4];
  _band = _zeusData select 1;_plan = +(_zeusData select 2);
 } else {
  private _attribute = uiNamespace getVariable "fieldlink_worldAttribute";_d setVariable ["attribute",_attribute];
  private _object = (get3DENSelected "object") param [0,objNull];
  private _class = getText (configOf _object >> "fieldlink_radioClass");
  _band = parseNumber (([_class] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE);
  _plan = parseSimpleArray (_attribute getVariable ["plan","[]"]);
 };
 _d setVariable ["band",_band];
 if (count _plan != 5) then {_plan = [[111,30] select _band,[111.1,30.1] select _band,[],0,[]];};
 private _rows = (_plan select 2) apply {private _row = +_x;if (count _row == 3) then {_row append ["",""];};_row};
 private _raw = [];
 if (!_zeus) then {
 {
  {
   if (_x isEqualType objNull && {_x isKindOf "fieldlink_radioNetPlanModule"}) then {
    private _saved = (_x get3DENAttribute "fieldlink_netPlan_channels") param [0,"[]"];
    if (_saved isEqualType "") then {_raw append parseSimpleArray _saved;};
   };
  } forEach _x;
 } forEach all3DENEntities;
 };
 private _netRows = if (_zeus) then {_zeusData select 3} else {[_band,_raw] call FIELDLINK_FUNC(radios,worldNetRows)};
 {if (count _rows < 128) then {_rows pushBackUnique _x;};} forEach _netRows;
 _plan set [2,_rows];
 _d setVariable ["plan",_plan];
 _d setVariable ["columns",[[.005,.23],[.25,.12],[.39,.12],[.54,.04],[.64,.04]]];
 private _make = {params ["_class","_id","_text","_x","_y","_w","_h"];private _c = _d ctrlCreate [_class,_id];_c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlSetText _text;_c ctrlCommit 0;_c};
 private _bg = ["RscText",-1,"",.12,.06,.76,.88] call _make;_bg ctrlSetBackgroundColor [.06,.07,.05,1];
 ["RscText",-1,"FIELDLINK / FIXED RADIO PROGRAMMING",.14,.08,.72,.04] call _make;
 ["RscText",-1,"Default PRI / ADD (MHz), used if no default channel is selected",.14,.13,.72,.04] call _make;
 ["RscEdit",17811,str (_plan select 0),.14,.18,.22,.04] call _make;["RscEdit",17812,str (_plan select 1),.39,.18,.22,.04] call _make;
 {
  (_d getVariable "columns" select _forEachIndex) params ["_left","_width"];
  if (_forEachIndex >= 3) then {_left = _left-.02;_width = .08;};
  private _heading = ["RscStructuredText",-1,"",.14+_left,.24,_width,.04] call _make;
  _heading ctrlSetStructuredText parseText format ["<t align='%1'>%2</t>",["left","center"] select (_forEachIndex >= 3),_x];
 } forEach ["Channel name","PRI MHz","ADD MHz","Monitor","Default"];
 private _g = ["RscControlsGroup",17813,"",.14,.29,.72,.45] call _make;_d setVariable ["group",_g];
 ["RscText",17814,format ["%1 compatible Radio Net Plan entries. Monitor hears PRI; Default sets PRI/ADD. Codes are retained.",count _netRows],.14,.75,.72,.07] call _make;
 { _x params ["_label","_action","_left"];private _button = ["RscButton",-1,_label,_left,.85,.21,.05] call _make;_button setVariable ["mode",_action];_button ctrlAddEventHandler ["ButtonClick",{params ["_c"];[_c getVariable "mode",ctrlParent _c] call FIELDLINK_FUNC(radios,worldEden);}];} forEach [["ADD CHANNEL","add",.14],["USE PLAN","save",.395],["CANCEL","cancel",.65]];
 ["draw",_d] call FIELDLINK_FUNC(radios,worldEden);
};
if (_mode == "cancel") exitWith {_d closeDisplay 2;};
if (_mode in ["save","add"]) then {
 private _rows = [];private _monitors = [];private _default = 0;private _bad = false;
 {
  _x params ["_name","_pri","_add","_monitor","_selected"];
  if (ctrlText _name != "" || {ctrlText _pri != ""} || {ctrlText _add != ""}) then {
   _rows pushBack ([ctrlText _name,parseNumber ctrlText _pri,parseNumber ctrlText _add]+(_name getVariable ["codes",["",""]]));
   if (cbChecked _monitor) then {_monitors pushBack count _rows;};
   if (cbChecked _selected) then {if (_default != 0) then {_bad = true;};_default = count _rows;};
  };
 } forEach (_d getVariable ["cells",[]]);
 private _plan = [parseNumber ctrlText (_d displayCtrl 17811),parseNumber ctrlText (_d displayCtrl 17812),_rows,_default,_monitors];
 _d setVariable ["plan",_plan];_d setVariable ["bad",_bad];
};
if (_mode == "save") exitWith {
 private _plan = _d getVariable "plan";
 if (_d getVariable ["bad",false] || {(([_d getVariable "band"]+_plan) call FIELDLINK_FUNC(radios,worldProfile)) isEqualTo []}) exitWith {(_d displayCtrl 17814) ctrlSetText "Check frequencies and choose at most one Default channel. SR 100-512; LR 30-99.9 MHz.";};
 if (_d getVariable ["zeus",false]) exitWith {
  ["worldSave",netId (_d getVariable "target"),[_plan,_d getVariable "revision"]] call FIELDLINK_FUNC(radios,request);
  (_d displayCtrl 17814) ctrlSetText "Applying radio configuration...";
 };
 (_d getVariable "attribute") setVariable ["plan",str _plan];_d closeDisplay 1;
};
if (_mode in ["draw","add"]) then {
 {{ctrlDelete _x;} forEach _x;} forEach (_d getVariable ["cells",[]]);
 private _plan = _d getVariable "plan";private _rows = +(_plan select 2);
 private _count = (10 max (count _rows + parseNumber (_mode == "add"))) min 128;
 private _cells = [];
 for "_i" from 0 to (_count-1) do {
  private _row = _rows param [_i,["","",""]];private _controls = [];
  for "_j" from 0 to 4 do {
   private _c = _d ctrlCreate [["RscEdit","RscCheckbox"] select (_j >= 3),-1,_d getVariable "group"];
   (_d getVariable "columns" select _j) params ["_left","_width"];
   _c ctrlSetPosition [safeZoneW*_left,safeZoneH*(.005+_i*.055),safeZoneW*_width,safeZoneH*.04];_c ctrlCommit 0;
   if (_j == 0) then {_c setVariable ["codes",[_row param [3,""],_row param [4,""]]];};
   if (_j < 3) then {_c ctrlSetTooltip format ["PRI code: %1 | ADD code: %2 (blank means unencrypted)",_row param [3,""],_row param [4,""]];};
   if (_j < 3) then {private _text = _row select _j;if !(_text isEqualType "") then {_text = str _text;};_c ctrlSetText _text;} else {_c cbSetChecked ([(_i+1) in (_plan select 4),(_i+1) == (_plan select 3)] select (_j == 4));};
   _controls pushBack _c;
  };
  _cells pushBack _controls;
 };
 _d setVariable ["cells",_cells];
};
