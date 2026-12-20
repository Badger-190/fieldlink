#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d","_state","_active","_type"];
private _g = _d displayCtrl 15551;private _pos = ctrlPosition _g;private _w = _pos select 2;private _h = _pos select 3;
private _game = ["",_type] select (_active && {_type != "circuit"});
if (_game != (_d getVariable ["gameBuilt",""])) then {
 {ctrlDelete _x;} forEach (allControls _d select {ctrlIDC _x >= 15900 && {ctrlIDC _x <= 15999}});
 _d setVariable ["gameBuilt",_game];_d setVariable ["tunePending",[]];
 private _make = {
  params ["_class","_id","_text","_x","_y","_cw","_ch",["_font",0.023]];
  private _c = _d ctrlCreate [_class,_id,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
  _c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor [0.94,0.91,0.8,1];_c ctrlCommit 0;_c
 };
 switch (_game) do {
  case "tune": {
   ["fieldlink_jamming_centeredText",15900,"SIGNAL TUNING",0.21,0.34,0.58,0.04] call _make;
   {
    _x params ["_label","_axis","_y"];
    ["RscText",15901+_axis,_label,0.22,_y,0.56,0.03] call _make;
    private _slider = ["RscXSliderH",15910+_axis,"",0.23,_y+0.04,0.54,0.035] call _make;
    _slider sliderSetRange [0,100];_slider sliderSetSpeed [1,5];_slider sliderSetPosition 0;_slider setVariable ["axis",_axis];
    _slider ctrlAddEventHandler ["SliderPosChanged",{
     params ["_c","_value"];(ctrlParent _c) setVariable ["tunePending",[_c getVariable "axis",_value]];
    }];
    ["RscProgress",15920+_axis,"",0.23,_y+0.085,0.54,0.014] call _make;
   } forEach [["FREQUENCY",0,0.40],["BANDWIDTH",1,0.55]];
  };
  case "sequence": {
   ["fieldlink_jamming_centeredText",15900,"SEQUENCE CAPTURE",0.21,0.34,0.58,0.04] call _make;
   for "_i" from 0 to 3 do {
    private _c = ["fieldlink_jamming_button",15910+_i,str (_i+1),0.25+(_i mod 2)*0.26,0.42+floor (_i/2)*0.13,0.23,0.10,0.04] call _make;
    private _lamp = ["RscText",15940+_i,"",0.25+(_i mod 2)*0.26,0.405+floor (_i/2)*0.13,0.23,0.012] call _make;
    _lamp ctrlSetBackgroundColor [0.14,0.15,0.12,1];
    _c setVariable ["input",_i];_c ctrlAddEventHandler ["ButtonClick",{["game",[(_this select 0) getVariable "input"]] call fieldlink_fnc_jamming_hackAction;}];
   };
  };
  case "packet": {
   ["fieldlink_jamming_centeredText",15900,"PACKET ROUTING",0.21,0.34,0.58,0.04] call _make;
   ["fieldlink_jamming_centeredText",15901,"",0.21,0.38,0.58,0.04] call _make;
   for "_i" from 0 to 2 do {
    private _line = ["RscText",15920+_i,"",0.23,0.47+_i*0.075,0.32,0.004] call _make;_line ctrlSetBackgroundColor [0.5,0.48,0.38,1];
    private _c = ["fieldlink_jamming_button",15910+_i,"",0.56,0.445+_i*0.075,0.21,0.05] call _make;
    _c setVariable ["input",_i];_c ctrlAddEventHandler ["ButtonClick",{["game",[(_this select 0) getVariable "input"]] call fieldlink_fnc_jamming_hackAction;}];
   };
   private _dot = ["RscText",15930,"",0.23,0.46,0.02,0.014] call _make;_dot ctrlSetBackgroundColor [1,0.7,0.2,1];
   ["fieldlink_jamming_centeredText",15902,"",0.21,0.68,0.58,0.035] call _make;
  };
  case "timing": {
   ["fieldlink_jamming_centeredText",15900,"TIMING LOCKS",0.21,0.34,0.58,0.04] call _make;
   private _track = ["RscText",15901,"",0.24,0.46,0.52,0.04] call _make;_track ctrlSetBackgroundColor [0.18,0.2,0.14,1];
   private _zone = ["RscText",15902,"",0.45,0.46,0.1,0.04] call _make;_zone ctrlSetBackgroundColor [0.25,0.6,0.22,0.8];
   private _bar = ["RscText",15903,"",0.24,0.45,0.008,0.06] call _make;_bar ctrlSetBackgroundColor [1,0.8,0.3,1];
   private _c = ["fieldlink_jamming_button",15910,"LOCK",0.27,0.58,0.46,0.07,0.032] call _make;
   _c ctrlAddEventHandler ["ButtonClick",{["game",[0]] call fieldlink_fnc_jamming_hackAction;}];
   ["fieldlink_jamming_centeredText",15904,"",0.21,0.69,0.58,0.03] call _make;
  };
 };
};
if (_game == "") exitWith {};
private _p = _state select 3;
(_d displayCtrl 15603) ctrlSetText "COMPLETE BEFORE TIME RUNS OUT";
switch (_game) do {
 case "tune": {
  private _pending = _d getVariable ["tunePending",[]];
  if (_pending isNotEqualTo [] && {diag_tickTime >= (_d getVariable ["tuneSendAt",0])}) then {
   _d setVariable ["tunePending",[]];_d setVariable ["tuneSendAt",diag_tickTime+0.1];["game",_pending] call fieldlink_fnc_jamming_hackAction;
  };
  for "_i" from 0 to 1 do {(_d displayCtrl (15920+_i)) progressSetPosition ((1-abs ((_p select _i)-(_p select (2+_i)))/50) max 0);};
  (_d displayCtrl 15606) ctrlSetText (["Maximize both bars and hold to lock.","SIGNAL STABLE... HOLD"] select ((_p select 5) >= 0));
 };
 case "sequence": {
  private _elapsed = serverTime-(_p select 2);private _index = floor (_elapsed/(_p select 3));
  private _show = _elapsed < count (_p select 0)*(_p select 3)+0.3;
  (_d displayCtrl 15603) ctrlSetText (["REPEAT THE SEQUENCE","WATCH THE SEQUENCE"] select _show);
  for "_i" from 0 to 3 do {
   private _lit = _index >= 0 && {_index < count (_p select 0)} && {_elapsed mod (_p select 3) < (_p select 3)*0.7} && {((_p select 0) select _index) == _i};
   private _c = _d displayCtrl (15910+_i);_c ctrlEnable (!_show);
   _c ctrlSetBackgroundColor ([[0.14,0.15,0.12,1],[0.9,0.55,0.08,1]] select _lit);
   (_d displayCtrl (15940+_i)) ctrlSetBackgroundColor ([[0.14,0.15,0.12,1],[1,0.65,0.05,1]] select _lit);
  };
  (_d displayCtrl 15606) ctrlSetText format ["%1 / %2 inputs",_p select 1,count (_p select 0)];
 };
 case "packet": {
  private _packet = (_p select 1) select ((_p select 2) min (count (_p select 1)-1));
  private _letters = ["A","B","C"];private _router = _packet select 0;
  (_d displayCtrl 15901) ctrlSetText format ["ROUTER %1 > %2",_router+1,_letters select (_packet select 1)];
  for "_i" from 0 to 2 do {(_d displayCtrl (15910+_i)) ctrlSetText format ["%1 > %2",_i+1,_letters select ((_p select 0) select _i)];};
  private _fraction = ((serverTime-(_p select 3))/(_p select 4)) max 0 min 1;
  (_d displayCtrl 15930) ctrlSetPosition [(0.23+0.30*_fraction)*_w,(0.463+_router*0.075)*_h];(_d displayCtrl 15930) ctrlCommit 0;
  (_d displayCtrl 15902) ctrlSetText format ["Blocked: %1 | Delivered: %2 / %3",_letters select (_packet select 2),_p select 2,count (_p select 1)];
  (_d displayCtrl 15606) ctrlSetText "Click its router to select the destination.";
 };
 case "timing": {
  private _position = [_p,serverTime] call fieldlink_fnc_jamming_timingPosition;
  (_d displayCtrl 15902) ctrlSetPosition [(0.24+0.52*((_p select 5)-(_p select 2)/2))*_w,0.46*_h,0.52*(_p select 2)*_w,0.04*_h];(_d displayCtrl 15902) ctrlCommit 0;
  (_d displayCtrl 15903) ctrlSetPosition [(0.24+0.52*_position)*_w,0.45*_h];(_d displayCtrl 15903) ctrlCommit 0;
  (_d displayCtrl 15904) ctrlSetText format ["%1 / %2 LOCKS",_p select 4,_p select 3];
  (_d displayCtrl 15606) ctrlSetText "Press LOCK while the bar is in green.";
 };
};

if (_game in ["sequence","packet","timing"]) then {
 private _budget = _p param [count _p-1];
 private _instructions = ctrlText (_d displayCtrl 15606);
 (_d displayCtrl 15606) ctrlSetText format ["%1 | Mistakes left: %2",_instructions,_budget select 0];
};
