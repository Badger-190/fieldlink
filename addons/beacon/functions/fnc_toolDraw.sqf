#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d",["_hud",false]];
private _app = missionNamespace getVariable ["fieldlink_tool_app","home"];
if (!(_d getVariable ["built",false])) then {
 _d setVariable ["built",true];_d setVariable ["hud",_hud];
 private _pos = uiNamespace getVariable ["fieldlink_jamming_position",[safeZoneX+safeZoneW*0.7,safeZoneY+safeZoneH*0.12]];
 private _h = safeZoneH*([0.84,0.48] select fieldlink_jamming_small);private _w = _h*(pixelW/pixelH)*(2/3);
 _pos set [0,((_pos select 0) max safeZoneX) min (safeZoneX+safeZoneW-_w)];_pos set [1,((_pos select 1) max safeZoneY) min (safeZoneY+safeZoneH-_h)];
 if (_app == "beacons") then {
  private _case = _d ctrlCreate ["RscPicture",15558];
  _case ctrlSetText FIELDLINK_QPATH(jamming,ui\tool.paa);
  _case ctrlSetPosition [_pos select 0,_pos select 1,_w,_h];_case ctrlCommit 0;
 };
 private _g = _d ctrlCreate ["RscControlsGroupNoScrollbars",15551];_g ctrlSetPosition [_pos select 0,_pos select 1,_w,_h];_g ctrlCommit 0;
 private _make = {
  params ["_class","_id","_text","_x","_y","_cw","_ch",["_font",0.025]];
  private _c = _d ctrlCreate [_class,_id,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
  if (!(_class in ["RscPicture","RscMapControl"])) then {_c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor [0.94,0.91,0.8,1];};_c ctrlCommit 0;_c
 };
 if (_app != "beacons") then {["RscPicture",15558,FIELDLINK_QPATH(jamming,ui\tool.paa),0,0,1,1] call _make;};
 ["RscText",15552,"",0.19,0.075,0.62,0.12] call _make;
 ["RscText",-1,"SIGNAL TOOL",0.205,0.17,0.59,0.035,0.027] call _make;
 private _title = ["RscText",15900,toUpper _app,0.205,0.22,0.59,0.04] call _make;
 _title ctrlSetBackgroundColor [0.4,0.28,0.08,0.65];
 if (_app == "home") then {
  _title ctrlSetText "APPLICATIONS";
  {
   _x params ["_label","_name"];private _y = 0.31+_forEachIndex*0.135;
   // Compact geometric app icons: radio bars, circuit nodes and a beacon mast.
   private _icon = ["RscText",-1,"",0.225,_y,0.09,0.075] call _make;_icon ctrlSetBackgroundColor [0.32,0.26,0.12,1];
   private _shape = switch (_name) do {
    case "jammer": {[[0.012,0.042,0.013,0.02],[0.035,0.028,0.013,0.034],[0.058,0.014,0.013,0.048]]};
    case "hacking": {[[0.014,0.016,0.02,0.02],[0.057,0.039,0.02,0.02],[0.028,0.024,0.038,0.006],[0.06,0.025,0.006,0.025]]};
    default {[[0.04,0.016,0.01,0.043],[0.022,0.056,0.048,0.006],[0.026,0.009,0.037,0.007]]};
   };
   {private _c = ["RscText",-1,"",0.225+(_x select 0),_y+(_x select 1),_x select 2,_x select 3] call _make;_c ctrlSetBackgroundColor [1,0.7,0.25,1];} forEach _shape;
   if (!_hud) then {private _b = ["fieldlink_jamming_button",-1,_label,0.33,_y,0.45,0.075] call _make;_b setVariable ["app",_name];_b ctrlAddEventHandler ["ButtonClick",{[(_this select 0) getVariable "app"] call fieldlink_fnc_beacon_toolApp;}];};
  } forEach [["JAMMER DETECTOR","jammer"],["HACKING","hacking"],["RESCUE BEACONS","beacons"]];
 };
 if (_app == "hacking") then {
  ["fieldlink_jamming_centeredText",15901,"SELECT A TARGET",0.205,0.28,0.59,0.04] call _make;
  if (!_hud) then {
   private _list = ["RscListbox",15907,"",0.205,0.34,0.59,0.30] call _make;
   _list ctrlAddEventHandler ["LBSelChanged",{
    params ["_list","_index"];
    fieldlink_hacking_selected = if (_index < 0) then {objNull} else {(_list getVariable ["targets",[]]) param [_index,objNull]};
   }];
   private _b = ["fieldlink_jamming_button",15902,"SELECT TARGET",0.205,0.69,0.59,0.06] call _make;
   _b ctrlAddEventHandler ["ButtonClick",{["select"] call fieldlink_fnc_jamming_hackAction;}];
  };

 };
 if (_app == "beacons") then {
  _title ctrlSetText "RESCUE BEACONS";
  // Map controls render in display space. Keep the map outside the draggable
  // controls group and explicitly anchor its rectangle to the handset.
  private _map = _d ctrlCreate ["RscMapControl",15903];
  _map ctrlMapSetPosition [(_pos select 0)+0.205*_w,(_pos select 1)+0.28*_h,0.59*_w,0.255*_h];
  _map ctrlAddEventHandler ["Draw",{_this call fieldlink_fnc_beacon_map;}];
  private _focus = missionNamespace getVariable ["fieldlink_beacon_selected",objNull];
  private _view = uiNamespace getVariable ["fieldlink_beacon_savedMapView",[]];
  private _scale = 0.15;private _centre = if (isNull _focus) then {getPosATL player} else {getPosATL _focus};
  if (count _view == 3 && {(_view select 0) == worldName}) then {_scale = _view select 1;_centre = _view select 2;};
  // Apply the viewport after the control has its final screen rectangle.
  [{
   params ["_map","_scale","_centre"];
   if (isNull _map) exitWith {};
   // Dynamic maps need their internal centre synchronized before animation.
   _map ctrlMapSetPosition [];
   ctrlMapAnimClear _map;
   _map ctrlMapAnimAdd [0,_scale,_centre];ctrlMapAnimCommit _map;
   _map setVariable ["viewReadyFrame",diag_frameNo+2];
  },[_map,_scale,_centre]] call CBA_fnc_execNextFrame;
  if (!_hud) then {
   // Leave native map pan and wheel navigation intact. Only observe left-clicks
   // for beacon selection; do not apply competing map animations during drag.
   _map ctrlAddEventHandler ["MouseButtonDown",{
    params ["_map","_button","_mx","_my"];
    if (_button != 0) exitWith {false};
    private _best = 28*28;private _target = objNull;
    private _records = if (diag_tickTime-(missionNamespace getVariable ["fieldlink_beacon_received",-10]) <= 2) then {missionNamespace getVariable ["fieldlink_beacon_records",[]]} else {[]};
    {
     private _object = _x select 0;
     if (!isNull _object && {alive _object} && {_object getVariable ["fieldlink_beacon_active",false]} && {!([_object] call FIELDLINK_FUNC(main,empDisabled))}) then {
      private _screen = _map ctrlMapWorldToScreen getPosATL _object;
      if (count _screen == 2) then {
       private _dx = ((_screen select 0)-_mx)/pixelW;private _dy = ((_screen select 1)-_my)/pixelH;
       private _distance = _dx*_dx+_dy*_dy;
       if (_distance < _best) then {_best = _distance;_target = _object;};
      };
     };
    } forEach _records;
    if (!isNull _target) then {fieldlink_beacon_selected = _target;};
    false
   }];
  };
  ["fieldlink_jamming_centeredText",15904,"NO BEACON SELECTED",0.205,0.54,0.59,0.035,0.020] call _make;
  ["RscPicture",15905,"\A3\ui_f\data\map\markers\military\arrow2_CA.paa",0.455,0.585,0.09,0.065] call _make;
  ["fieldlink_jamming_centeredText",15906,"",0.205,0.66,0.59,0.04,0.023] call _make;
  ["fieldlink_jamming_centeredText",-1,"Arrow up: move straight ahead",0.205,0.71,0.59,0.03,0.018] call _make;
 };
 if (!_hud) then {
  {
   _x params ["_label","_action","_px"];
   private _b = ["fieldlink_jamming_button",-1,_label,_px,0.80,0.135,0.038,0.019] call _make;
   _b setVariable ["action",_action];_b ctrlAddEventHandler ["ButtonClick",{
    private _a = (_this select 0) getVariable "action";
    switch (_a) do {case "home": {["home"] call fieldlink_fnc_beacon_toolApp;};case "pin": {[ctrlParent (_this select 0)] call fieldlink_fnc_beacon_mapSave;(ctrlParent (_this select 0)) closeDisplay 2;};default {[_a] call fieldlink_fnc_jamming_detector;};};
   }];
  } forEach [["HOME","home",0.205],["SIZE","minimize",0.357],["PIN","pin",0.509],["CLOSE","close",0.661]];
  if (!(_d getVariable ["dragHandlers",false])) then {
   _d setVariable ["dragHandlers",true];
   _d displayAddEventHandler ["MouseButtonDown",{
    params ["_display","_button"];if (_button != 0) exitWith {};
    private _m = getMousePosition;private _p = ctrlPosition (_display displayCtrl 15551);
    private _rx = ((_m select 0)-(_p select 0))/(_p select 2);private _ry = ((_m select 1)-(_p select 1))/(_p select 3);
    if (_rx >= 0.19 && {_rx <= 0.81} && {_ry >= 0.075} && {_ry <= 0.195}) then {_display setVariable ["drag",[(_m select 0)-(_p select 0),(_m select 1)-(_p select 1)]];};
   }];
   _d displayAddEventHandler ["MouseButtonUp",{(_this select 0) setVariable ["drag",[]];}];
  };
 };
};
private _drag = _d getVariable ["drag",[]];
if (!_hud && {_drag isNotEqualTo []}) then {
 private _m = getMousePosition;private _g = _d displayCtrl 15551;private _p = ctrlPosition _g;
 private _x = (((_m select 0)-(_drag select 0)) max safeZoneX) min (safeZoneX+safeZoneW-(_p select 2));
 private _y = (((_m select 1)-(_drag select 1)) max safeZoneY) min (safeZoneY+safeZoneH-(_p select 3));
 _g ctrlSetPosition [_x,_y];_g ctrlCommit 0;uiNamespace setVariable ["fieldlink_jamming_position",[_x,_y]];
};
if (_app == "hacking") then {
 private _targets = missionNamespace getVariable ["fieldlink_hacking_nearby",[]];
 private _list = _d displayCtrl 15907;
 private _target = missionNamespace getVariable ["fieldlink_hacking_selected",objNull];
 if (!(_target in _targets)) then {_target = objNull;fieldlink_hacking_selected = objNull;};
 if (!_hud && {(_list getVariable ["targets",[]]) isNotEqualTo _targets}) then {
  lbClear _list;_list setVariable ["targets",_targets];
  {_list lbAdd ([_x] call fieldlink_fnc_jamming_hackLabel);} forEach _targets;
  _list lbSetCurSel (_targets find _target);
 };
 (_d displayCtrl 15902) ctrlEnable (!isNull _target);
 (_d displayCtrl 15901) ctrlSetText (if (isNull _target) then {["SELECT A TARGET","NO HACKABLE TARGETS"] select (_targets isEqualTo [])} else {[_target] call fieldlink_fnc_jamming_hackLabel});

};
if (_app == "beacons") then {
 private _map = _d displayCtrl 15903;
 private _panel = ctrlPosition (_d displayCtrl 15551);
 private _case = _d displayCtrl 15558;
 if ((_case getVariable ["anchoredRect",[]]) isNotEqualTo _panel) then {_case ctrlSetPosition _panel;_case ctrlCommit 0;_case setVariable ["anchoredRect",_panel];};
 private _rect = [(_panel select 0)+0.205*(_panel select 2),(_panel select 1)+0.28*(_panel select 3),0.59*(_panel select 2),0.255*(_panel select 3)];
 if ((_map getVariable ["anchoredRect",[]]) isNotEqualTo _rect) then {_map ctrlMapSetPosition _rect;_map setVariable ["anchoredRect",_rect];};
 private _records = if (diag_tickTime-(missionNamespace getVariable ["fieldlink_beacon_received",-10]) <= 2) then {missionNamespace getVariable ["fieldlink_beacon_records",[]]} else {[]};
 _records = _records select {!isNull (_x select 0) && {alive (_x select 0)} && {(_x select 0) getVariable ["fieldlink_beacon_active",false]}};
 private _objects = _records apply {_x select 0};
 private _selected = missionNamespace getVariable ["fieldlink_beacon_selected",objNull];
 if (!(_selected in _objects)) then {_selected = _objects param [0,objNull];fieldlink_beacon_selected = _selected;};
 private _valid = !isNull _selected;
 (_d displayCtrl 15905) ctrlShow _valid;
 (_d displayCtrl 15904) ctrlSetText (if (_valid) then {format ["RESCUE BEACON %1",(_records select (_objects find _selected)) select 1]} else {"NO ELIGIBLE BEACONS"});
 (_d displayCtrl 15906) ctrlSetText (if (_valid) then {format ["%1 m | BEARING %2",round (player distance2D _selected),round (player getDir _selected)]} else {"Waiting for a rescue signal"});
 if (_valid) then {(_d displayCtrl 15905) ctrlSetAngle [((player getDir _selected)-getDir player+360) mod 360,0.5,0.5];};
};
