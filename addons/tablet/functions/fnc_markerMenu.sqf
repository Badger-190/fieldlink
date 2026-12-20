#include "\z\fieldlink\addons\main\script_function.hpp"
// Compact native cTab-style menus. cTab authors: Riouken, Gundy.
disableSerialization;
params ["_action",["_value",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {(_d getVariable ["page",""]) != "bft"}) exitWith {};
private _map = _d getVariable ["mapControl",controlNull];
private _p = +(_d getVariable ["markerPayload",[]]);
if (count _p < 7) exitWith {};
if (_action == "cancel") exitWith {["cancel"] call FIELDLINK_FUNC(tablet,marker);};
if (_action == "shareLoad") exitWith {["markerShareTargets",[_p select 5]] call FIELDLINK_FUNC(tablet,request);};
if (_action == "shareSend") exitWith {
 ["markerShare",[_p select 5,_value]] call FIELDLINK_FUNC(tablet,request);
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);
};
if (_action == "delete") exitWith {
 if (_d getVariable ["opsEdit",false]) then {["deleteMarker"] call FIELDLINK_FUNC(tablet,opsLocal);} else {["delete",[_p select 5]] call FIELDLINK_FUNC(tablet,request);};
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);
};
private _stamp = _d getVariable ["markerStamp",""];
if (_action == "sharePage") then {_d setVariable ["markerSharePage",_value];_action = "show";_value = _d getVariable ["markerShareStage","shareSquad"];};
if (_action == "label") then {_value = ctrlText (_d displayCtrl 17864);};
private _step = [_p,_action,_value,_stamp] call FIELDLINK_FUNC(tablet,markerMenuStep);
_step params ["_stage","_commit","_next"];
_p = _next;
_d setVariable ["markerPayload",_p];
if (_commit) exitWith {
 if (_d getVariable ["opsEdit",false]) then {["marker",_p] call FIELDLINK_FUNC(tablet,opsLocal);} else {
  [["add","edit"] select ((_p select 5) >= 0),_p] call FIELDLINK_FUNC(tablet,request);
 };
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
["cancel"] call FIELDLINK_FUNC(tablet,marker);
_map ctrlEnable false;
private _entries = [_stage,_p select 1] call FIELDLINK_FUNC(tablet,markerMenuEntries);
if (_stage == "context" && {!(_d getVariable ["opsEdit",false])}) then {
 _entries = if (_d getVariable ["markerCanEdit",false]) then {[["Edit","show","edit"],["Delete","delete",[]]]} else {[]};
 if (fieldlink_tablet_role in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"] || {"fireteam" in (fieldlink_tablet_access select 3)}) then {_entries pushBack ["Share","shareLoad",[]];};
 _entries pushBack ["Cancel","cancel",[]];
};
if (_stage == "share") then {
 private _targets = _d getVariable ["markerShareTargets",[]]; _entries = [];
 if ((_targets findIf {(_x select 2) == "side"}) >= 0) then {_entries pushBack ["Entire side","shareSend","side"];};
 if ((_targets findIf {(_x select 2) == "platoon"}) >= 0) then {_entries pushBack ["Platoons","show","sharePlatoon"];};
 if ((_targets findIf {(_x select 2) == "squad"}) >= 0) then {_entries pushBack ["Squads","show","shareSquad"];};
 _d setVariable ["markerSharePage",0];
 _entries pushBack ["Cancel","cancel",[]];
};
if (_stage in ["sharePlatoon","shareSquad"]) then {
 _d setVariable ["markerShareStage",_stage];
 private _kind = ["squad","platoon"] select (_stage == "sharePlatoon");
 private _targets = (_d getVariable ["markerShareTargets",[]]) select {(_x select 2) == _kind};
 private _page = _d getVariable ["markerSharePage",0];
 _entries = (_targets select [_page*8,8]) apply {[_x select 1,"shareSend",_x select 0]};
 if (_page > 0) then {_entries pushBack ["Previous","sharePage",_page-1];};
 if (count _targets > (_page+1)*8) then {_entries pushBack ["Next","sharePage",_page+1];};
 _entries pushBack ["Back","show","share"];
};
if (_stage == "label") then {_entries = [["Save label","label",[]],["Cancel","cancel",[]]];};
private _bounds = ctrlPosition _map; _bounds params ["_mx","_my","_mw","_mh"];
private _rowH = (_mh/16) min (safeZoneH*.028);
private _width = (_mw*.27) max (pixelW*190); _width = _width min _mw;
private _rows = count _entries;
if (_stage == "direction") then {_rows = 5;};
if (_stage == "label") then {_rows = 4;};
private _height = _rows*_rowH;
private _anchor = _d getVariable ["markerAnchor",[_mx,_my]];
private _left = ((_anchor select 0) max _mx) min (_mx+_mw-_width);
private _top = ((_anchor select 1) max _my) min (_my+_mh-_height);
private _controls = [];
private _catalog = call FIELDLINK_FUNC(tablet,catalog);
{
 _x params ["_text","_act","_val",["_iconIndex",-1]];
 private _row = _forEachIndex; private _col = 0; private _cols = 1;
 if (_stage == "direction" && {_forEachIndex > 0 && {_forEachIndex < 10}}) then {_row = 1+floor ((_forEachIndex-1)/3);_col = (_forEachIndex-1) mod 3;_cols = 3;};
 if (_stage == "direction" && {_forEachIndex == 10}) then {_row = 4;};
 if (_stage == "label") then {_row = _row+2;};
 private _button = _d ctrlCreate ["fieldlink_tablet_menuButton",-1];
 _button ctrlSetPosition [_left+_col*_width/_cols,_top+_row*_rowH,_width/_cols,_rowH];
 _button ctrlSetFont "RobotoCondensed"; _button ctrlSetFontHeight (_rowH*.8);
 _button ctrlSetText "";
 _button setVariable ["markerAction",[_act,_val]];
 _button ctrlAddEventHandler ["ButtonClick",{((_this select 0) getVariable "markerAction") call FIELDLINK_FUNC(tablet,markerMenu);}];
 _button ctrlCommit 0; _controls pushBack _button;
 private _texture = "";
 if (_iconIndex >= 0) then {
  _texture = _catalog select _iconIndex select 1;
  if ((_texture select [0,1]) != "\") then {_texture = getText (configFile >> "CfgMarkers" >> _texture >> "icon");};
 };
 if (_stage == "formation" && {_forEachIndex in [1,2,3,4]}) then {_texture = format ["\A3\ui_f\data\map\markers\nato\group_%1.paa",_forEachIndex-1];};
 if (_texture != "") then {
  private _icon = _d ctrlCreate ["RscPicture",-1];
  _icon ctrlSetPosition [_left,_top+_row*_rowH,_rowH*pixelW/pixelH,_rowH];
  _icon ctrlSetText _texture; if (_iconIndex >= 0) then {_icon ctrlSetTextColor (_catalog select _iconIndex select 2);}; _icon ctrlEnable false; _icon ctrlCommit 0; _controls pushBack _icon;
 };
 // Text is a separate disabled control with an actual icon gutter. Native buttons trim spaces.
 private _gutter = if (_texture == "") then {4*pixelW} else {_rowH*pixelW/pixelH+6*pixelW};
 private _label = _d ctrlCreate ["fieldlink_tablet_menuLabel",-1];
 _label ctrlSetPosition [_left+_col*_width/_cols+_gutter,_top+_row*_rowH,(_width/_cols-_gutter) max pixelW,_rowH];
 _label ctrlSetFont "RobotoCondensed";_label ctrlSetFontHeight (_rowH*.8);_label ctrlSetText _text;
 _label ctrlEnable false;_label ctrlCommit 0;_controls pushBack _label;
 _button ctrlSetTooltip _text;
} forEach _entries;
if (_stage == "label") then {
 private _edit = _d ctrlCreate ["RscEdit",17864];
 _edit ctrlSetPosition [_left,_top,_width,_rowH*2]; _edit ctrlSetText (_p select 2);
 _edit ctrlSetFontHeight (_rowH*.8);_edit ctrlSetBackgroundColor [.06,.1,.06,1];_edit ctrlCommit 0;
 _controls pushBack _edit; ctrlSetFocus _edit;
};
_d setVariable ["markerControls",_controls];
