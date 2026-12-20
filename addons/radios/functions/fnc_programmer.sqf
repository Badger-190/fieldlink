#include "\z\fieldlink\addons\main\script_function.hpp"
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
if (_mode == "editSave") exitWith {
 private _fields = _d getVariable ["channelFields",[]];
 private _values = _fields apply {ctrlText _x};
 _values params ["_name","_pri","_add","_priCode","_addCode"];
 private _data = [_name,_pri,_kind,0,["0000",_priCode] select (_priCode != ""),_priCode != "",_add,["0000",_addCode] select (_addCode != ""),_addCode != ""];
 private _ok = ["put",_kind,[_d getVariable ["channelEditIndex",-1],_data]] call FIELDLINK_FUNC(radios,channels);
 if (_ok) then {["channels",_d] call FIELDLINK_FUNC(radios,programmer);} else {
  (_d getVariable "channelEditError") ctrlSetText "Check name, band and 4-digit codes.";
  [{format ["[Fieldlink radios] Personal channel validation failed: %1",_kind]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
private _tab = _d getVariable ["programmerTab","channels"];
if (_mode in ["channels","audio","edit"]) then {_tab = _mode;_d setVariable ["programmerTab",_tab];_d setVariable ["programmerPage",0];};
private _rows = ["rows",_kind] call FIELDLINK_FUNC(radios,channels);
if (_mode == "toggle") then {
 private _show = !(_d getVariable ["programmerShown",true]);_d setVariable ["programmerShown",_show];uiNamespace setVariable ["fieldlink_programmerShown"+_kind,_show];
};
private _programmers = (items player + assignedItems player) select {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_deviceType") == "Programmer"};
private _has = _programmers isEqualTo [] || {([player,"Programmer"] call FIELDLINK_FUNC(main,deviceItem)) != ""};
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
if (_tab == "edit" && {_mode == "draw"}) exitWith {};
private _signature = str [_kind,_page,_w,_h,_tab,_rows,["status",_kind] call FIELDLINK_FUNC(radios,channels),missionNamespace getVariable ["fieldlink_channelSelected_"+_kind,0],(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelMonitors_"+_kind,[]],missionNamespace getVariable ["fieldlink_radios_scanning",false],(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelGain_"+_kind+"_0",1],(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelGain_"+_kind+"_1",1],missionNamespace getVariable ["fieldlink_radios_prioritySlot",-1],FIELDLINK_VAR(radios,clientStates) getOrDefault [FIELDLINK_VAR(radios,selected),[]]];
if ((_d getVariable ["programmerSignature",[]]) isEqualTo _signature) exitWith {["layout","Programmer",_d,[_kind,_tab,_g,_w,_h]] call FIELDLINK_FUNC(main,uiProvider);};
_d setVariable ["programmerSignature",_signature];
{ctrlDelete _x;} forEach (_d getVariable ["programmerChildren",[]]);
private _children = [];
private _make = {
 params ["_class","_text","_x","_y","_cw","_ch",["_font",.022]];
 private _c = _d ctrlCreate [_class,-1,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
 if (_class != "RscPicture") then {_c ctrlSetFont (["value","nativeFont","RobotoCondensedBold"] call FIELDLINK_FUNC(main,theme));_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor (["color","ink",[.94,.91,.8,1]] call FIELDLINK_FUNC(main,theme));};
 if (_class == "fieldlink_radios_programmerButton") then {_c ctrlSetBackgroundColor (["color","button",[.19,.20,.14,1]] call FIELDLINK_FUNC(main,theme));};
 _c setVariable ["fieldlink_uiRole","element:"+str count _children];
 _c ctrlCommit 0;_children pushBack _c;_c
};
["RscPicture",(["value","programmerTexture",FIELDLINK_QPATH(radios,ui\programmer.paa)] call FIELDLINK_FUNC(main,theme)),0,0,1,1] call _make;
["RscText","RADIO PROGRAMMER",.205,.17,.59,.04,.026] call _make;
private _header = ["RscText",["LONG RANGE","SHORT RANGE"] select (_kind == "SR"),.205,.225,.59,.04] call _make;_header ctrlSetBackgroundColor (["color","panel",[.4,.28,.08,.7]] call FIELDLINK_FUNC(main,theme));
{
 _x params ["_text","_mode","_left"];
 private _b = ["fieldlink_radios_programmerButton",_text,_left,.275,.285,.035,.016] call _make;
 _b setVariable ["mode",_mode];_b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;[_c getVariable "mode",ctrlParent _c] call FIELDLINK_FUNC(radios,programmer);}];
 } forEach [["CHANNELS","channels",.205],["AUDIO","audio",.51]];
[_d,_kind,_make,_page,_rows,_tab] call FIELDLINK_FUNC(radios,channelPage);
_d setVariable ["programmerChildren",_children];
["layout","Programmer",_d,[_kind,_tab,_g,_w,_h]] call FIELDLINK_FUNC(main,uiProvider);
