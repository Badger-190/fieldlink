#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_control",["_value",""]];
if (_mode == "attributeSave") exitWith {_control getVariable ["channels","[]"]};
if (_mode == "attributeLoad") exitWith {
 _control setVariable ["channels",_value];
 private _edit = _control controlsGroupCtrl 100;_edit ctrlShow false;
 private _button = (ctrlParent _control) ctrlCreate ["RscButton",17999,_control];
 _button ctrlSetPosition ctrlPosition _edit;_button ctrlSetText "EDIT RADIO CHANNELS";_button ctrlCommit 0;
 _button ctrlAddEventHandler ["ButtonClick",{["open",ctrlParentControlsGroup (_this select 0)] call FIELDLINK_FUNC(radios,presetEden);}];
};
if (_mode == "open") exitWith {
 uiNamespace setVariable ["fieldlink_presetAttribute",_control];
 (ctrlParent _control) createDisplay "fieldlink_presetEdenDialog";
};
private _d = _control;
if (_mode == "load") exitWith {
 private _attribute = uiNamespace getVariable ["fieldlink_presetAttribute",controlNull];
 _d setVariable ["attribute",_attribute];
 private _rows = parseSimpleArray (_attribute getVariable ["channels","[]"]);
 _rows = _rows apply {private _r = +_x;while {count _r < 5} do {_r pushBack "";};_r};
 while {count _rows < 10} do {_rows pushBack ["","","","",""];};
 _d setVariable ["rows",_rows];
 private _bg = _d ctrlCreate ["RscText",-1];_bg ctrlSetPosition [safeZoneX+safeZoneW*.14,safeZoneY+safeZoneH*.08,safeZoneW*.72,safeZoneH*.84];_bg ctrlSetBackgroundColor [.06,.07,.05,1];_bg ctrlCommit 0;
 private _make = {
  params ["_class","_id","_text","_x","_y","_w","_h"];
  private _c = _d ctrlCreate [_class,_id];_c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlSetText _text;_c ctrlCommit 0;_c
 };
 ["RscText",-1,"FIELDLINK / RADIO NET PLAN",.16,.10,.68,.05] call _make;
 {
  _x params ["_title","_left","_width"];
  private _heading = ["RscStructuredText",-1,"",_left,.17,_width,.04] call _make;
  _heading ctrlSetStructuredText parseText format ["<t align='center'>%1</t>",_title];
 } forEach [["Name",.18,.18],["PRI frequency",.37,.11],["PRI code",.49,.10],["ADD frequency",.60,.11],["ADD code",.72,.10]];
 private _g = ["RscControlsGroup",17801,"",.16,.22,.68,.52] call _make;_d setVariable ["rowGroup",_g];
 ["RscText",17802,"Blank ADD = frequency preset. Paired PRI/ADD = channel. Codes: four digits.",.16,.75,.68,.04] call _make;
 private _add = ["RscButton",-1,"ADD CHANNEL",.16,.83,.20,.05] call _make;
 _add ctrlAddEventHandler ["ButtonClick",{["add",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,presetEden);}];
 private _save = ["RscButton",-1,"USE CHANNELS",.40,.83,.20,.05] call _make;
 _save ctrlAddEventHandler ["ButtonClick",{["save",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,presetEden);}];
 private _cancel = ["RscButton",-1,"CANCEL",.64,.83,.20,.05] call _make;
 _cancel ctrlAddEventHandler ["ButtonClick",{(ctrlParent (_this select 0)) closeDisplay 2;}];
 ["draw",_d] call FIELDLINK_FUNC(radios,presetEden);
};
if (_mode in ["save","add"]) then {
 private _rows = (_d getVariable ["cells",[]]) apply {_x apply {ctrlText _x}};
 _d setVariable ["rows",_rows];
};
if (_mode == "save") exitWith {
 private _rows = _d getVariable "rows";
 private _bad = _rows findIf {
  _x params ["_name","_frequency","_code"];
  private _data = [_name,_frequency,"",0,["0000",_code] select (_code != ""),_code != ""];
  if ((_x select 3) != "") then {private _a = _x select 4;_data append [_x select 3,["0000",_a] select (_a != ""),_a != ""];};
  (_x isNotEqualTo ["","","","",""]) && {(([_data] call FIELDLINK_FUNC(radios,presetValidate)) isEqualTo [])}
 };
 if (_bad >= 0) exitWith {(_d displayCtrl 17802) ctrlSetText format ["Check row %1: name, valid frequency with one decimal, and optional four-digit code.",_bad+1];};
 (_d getVariable "attribute") setVariable ["channels",str _rows];
 _d closeDisplay 1;
};
if (_mode == "add") then {
 private _rows = _d getVariable "rows";
 if (count _rows < 128) then {_rows pushBack ["","","","",""];};
};
if (_mode in ["draw","add"]) then {
 { {ctrlDelete _x;} forEach _x; } forEach (_d getVariable ["cells",[]]);
 private _cells = [];
 {
  private _row = [];private _i = _forEachIndex;
  {
   private _c = _d ctrlCreate ["RscEdit",-1,_d getVariable "rowGroup"];
   _c ctrlSetPosition [safeZoneW*([.02,.21,.33,.44,.56] select _forEachIndex),safeZoneH*(.005+_i*.05),safeZoneW*([.18,.11,.10,.11,.10] select _forEachIndex),safeZoneH*.04];
   _c ctrlSetText _x;_c ctrlCommit 0;_row pushBack _c;
  } forEach _x;
  _cells pushBack _row;
 } forEach (_d getVariable "rows");
 _d setVariable ["cells",_cells];
};
