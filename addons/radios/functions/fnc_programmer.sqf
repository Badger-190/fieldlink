#include "..\script_component.hpp"
disableSerialization;
params ["_mode","_d",["_picture",controlNull],["_kind",""]];
if (isNull _d) exitWith {};
if (_mode == "init") exitWith {
 _d setVariable ["programmerPicture",_picture];_d setVariable ["programmerKind",_kind];
 _d setVariable ["programmerRadioControls",allControls _d];
 _d setVariable ["programmerShown",uiNamespace getVariable ["fieldlink_programmerShown"+_kind,true]];
 _d setVariable ["programmerPage",0];
 _d setVariable ["programmerOriginalBounds",+(_d getVariable ["fieldlink_panelBounds",[]])];
 _d displayAddEventHandler ["MouseMoving",{["draw",_this select 0] call FIELDLINK_FUNC(radios,programmer);}];
 ["draw",_d] call FIELDLINK_FUNC(radios,programmer);
};
if (isNull (_d getVariable ["programmerPicture",controlNull])) exitWith {};
_kind = _d getVariable "programmerKind";
private _snapshot = missionNamespace getVariable ["fieldlink_radios_presetClient",[0,[]]];
private _rows = (_snapshot select 1) select {(_x select 3) == _kind};
if (_mode == "toggle") then {
 private _show = !(_d getVariable ["programmerShown",true]);_d setVariable ["programmerShown",_show];uiNamespace setVariable ["fieldlink_programmerShown"+_kind,_show];
};
private _has = _rows isNotEqualTo [];
private _show = _has && {_d getVariable ["programmerShown",true]};
private _g = _d getVariable ["programmerGroup",controlNull];
if (_has && {isNull _g}) then {
 // LR needs a reserved area beside it. Resize the complete root-control layout once.
 if (_kind == "LR") then {
  private _r = ctrlPosition (_d getVariable "programmerPicture");
  private _scale = (safeZoneW*.64/(_r select 2)) min 1;
  private _left = safeZoneX+safeZoneW*.02;private _top = safeZoneY+(safeZoneH-(_r select 3)*_scale)/2;
  {
   private _p = ctrlPosition _x;
   _x ctrlSetPosition [_left+((_p select 0)-(_r select 0))*_scale,_top+((_p select 1)-(_r select 1))*_scale,(_p select 2)*_scale,(_p select 3)*_scale];_x ctrlCommit 0;
  } forEach (_d getVariable "programmerRadioControls");
 };
 _g = _d ctrlCreate ["RscControlsGroupNoScrollbars",17600];_d setVariable ["programmerGroup",_g];
 private _toggle = _d ctrlCreate ["fieldlink_radios_screenButton",17601];_d setVariable ["programmerToggle",_toggle];
 _toggle ctrlSetTextColor [.84,.82,.70,1];_toggle ctrlSetFont "RobotoCondensedBold";_toggle ctrlSetFontHeight (safeZoneH * ([.014,.010] select (_kind == "LR")));
 _toggle ctrlAddEventHandler ["ButtonClick",{["toggle",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,programmer);}];
 private _r = ctrlPosition (_d getVariable "programmerPicture");_r params ["_left","_top","_w","_h"];
 _toggle ctrlSetPosition (if (_kind == "SR") then {[_left+_w*.39,_top+_h*.88,_w*.21,_h*.026]} else {[_left+_w*.80,_top+_h*.56,_w*.095,_h*.10]});_toggle ctrlCommit 0;
 if (_kind == "SR") then {
  private _p = ctrlPosition _toggle;private _o = _d getVariable "fieldlink_panelOffset";
  _p set [0,(_p select 0)-(_o select 0)];_p set [1,(_p select 1)-(_o select 1)];
  (_d getVariable "fieldlink_panelControls") pushBack [_toggle,_p];
 };
};
if (isNull _g) exitWith {};
private _toggle = _d getVariable "programmerToggle";
_toggle ctrlShow _has;_toggle ctrlSetText (["SHOW PROGRAMMER","HIDE PROGRAMMER"] select _show);
_g ctrlShow _show;
private _h = safeZoneH*.74;private _w = _h*(pixelW/pixelH)*(2/3);private _gap = safeZoneW*.012;
if (_kind == "SR") then {
 private _b = +(_d getVariable "programmerOriginalBounds");
 _b set [2,(_b select 2)+([0,_gap+_w] select _show)];
 _d setVariable ["fieldlink_panelBounds",_b];["apply",_d] call FIELDLINK_FUNC(main,panelDrag);
};
private _r = ctrlPosition (_d getVariable "programmerPicture");
private _right = (_r select 0)+(_r select 2)*([1,.63] select (_kind == "SR"));
private _left = (_right+_gap) min (safeZoneX+safeZoneW-_w);
private _top = (((_r select 1)+(_r select 3)*.20) max safeZoneY) min (safeZoneY+safeZoneH-_h);
_g ctrlSetPosition [_left,_top,_w,_h];_g ctrlCommit 0;
private _page = (_d getVariable ["programmerPage",0]) min ((ceil (count _rows/6)-1) max 0);
if (_mode == "next") then {_page = (_page+1) min ((ceil (count _rows/6)-1) max 0);};
if (_mode == "previous") then {_page = (_page-1) max 0;};
_d setVariable ["programmerPage",_page];
private _signature = [_snapshot,_kind,_page,_w,_h];
if ((_d getVariable ["programmerSignature",[]]) isEqualTo _signature) exitWith {};
_d setVariable ["programmerSignature",_signature];
{ctrlDelete _x;} forEach (_d getVariable ["programmerChildren",[]]);
private _children = [];
private _make = {
 params ["_class","_text","_x","_y","_cw","_ch",["_font",.022]];
 private _c = _d ctrlCreate [_class,-1,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
 if (_class != "RscPicture") then {_c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor [.94,.91,.8,1];};
 _c ctrlCommit 0;_children pushBack _c;_c
};
["RscPicture",FIELDLINK_QPATH(radios,ui\programmer.paa),0,0,1,1] call _make;
["RscText","RADIO PROGRAMMER",.205,.17,.59,.04,.026] call _make;
private _header = ["RscText",["LONG RANGE","SHORT RANGE"] select (_kind == "SR"),.205,.225,.59,.04] call _make;_header ctrlSetBackgroundColor [.4,.28,.08,.7];
{_x params ["_text","_left","_width"];["RscText",_text,_left,.29,_width,.03,.016] call _make;} forEach [["CHANNEL",.205,.23],["FREQ",.435,.12],["PRI",.56,.10],["ADD",.68,.11]];
{
 private _row = _x;private _y = .34+_forEachIndex*.058;
 private _name = _row select 1;private _label = ["RscText",if (count _name > 12) then {(_name select [0,10])+"..."} else {_name},.205,_y,.23,.04,.017] call _make;_label ctrlSetTooltip _name;
 ["RscText",[_row select 2] call FIELDLINK_FUNC(radios,formatChannel),.435,_y,.12,.04,.019] call _make;
 for "_slot" from 0 to 1 do {
  private _b = ["fieldlink_radios_programmerButton","SET",.56+_slot*.12,_y,.105,.04,.018] call _make;
  _b ctrlSetBackgroundColor [.19,.20,.14,1];_b setVariable ["preset",[_row select 0,_slot,_snapshot select 0]];
  _b ctrlAddEventHandler ["ButtonClick",{
   private _c = _this select 0;private _d = ctrlParent _c;
   if (_d getVariable ["presetPending",false]) exitWith {};
   _d setVariable ["presetPending",true];
   ["preset",FIELDLINK_VAR(radios,selected),_c getVariable "preset"] call FIELDLINK_FUNC(radios,request);
   [_d] spawn {disableSerialization;params ["_d"];sleep 5;if (!isNull _d) then {_d setVariable ["presetPending",false];};};
  }];
 };
} forEach (_rows select [_page*6,6]);
{_x params ["_text","_mode","_left"];private _b = ["fieldlink_radios_programmerButton",_text,_left,.73,.20,.04,.018] call _make;_b setVariable ["mode",_mode];_b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;[_c getVariable "mode",ctrlParent _c] call FIELDLINK_FUNC(radios,programmer);}];} forEach [["PREVIOUS","previous",.205],["NEXT","next",.59]];
["RscText",format ["%1 / %2",_page+1,(ceil (count _rows/6)) max 1],.425,.73,.16,.04,.018] call _make;
private _hide = ["fieldlink_radios_programmerButton","HIDE PROGRAMMER",.205,.80,.59,.04,.02] call _make;
_hide ctrlAddEventHandler ["ButtonClick",{["toggle",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,programmer);}];
_d setVariable ["programmerChildren",_children];
