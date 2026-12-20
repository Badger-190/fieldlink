#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d",["_hud",false],["_rebuild",false]];
if (isNull _d) exitWith {};
_hud = _d getVariable ["hud",_hud];
if (_rebuild) then {{ctrlDelete _x;} forEach allControls _d;_d setVariable ["built",false];_d setVariable ["hackBuilt",false];_d setVariable ["gameBuilt",""];};
if (!isNil "fieldlink_fnc_beacon_toolDraw" && {(missionNamespace getVariable ["fieldlink_tool_app","home"]) != "jammer"} && {!(missionNamespace getVariable ["fieldlink_jamming_hackView",false])}) exitWith {[_d,_hud] call fieldlink_fnc_beacon_toolDraw;["layout","SignalTool",_d,[_hud,missionNamespace getVariable ["fieldlink_tool_app","home"]]] call FIELDLINK_FUNC(main,uiProvider);};
if (!(_d getVariable ["built",false])) then {
 _d setVariable ["built",true];_d setVariable ["hud",_hud];
 private _pos = uiNamespace getVariable ["fieldlink_jamming_position",[safeZoneX+safeZoneW*0.7,safeZoneY+safeZoneH*0.12]];
 private _h = safeZoneH * ([0.84,0.48] select fieldlink_jamming_small);
 private _w = _h*(pixelW/pixelH)*(2/3);
 _pos set [0,((_pos select 0) max safeZoneX) min (safeZoneX+safeZoneW-_w)];
 _pos set [1,((_pos select 1) max safeZoneY) min (safeZoneY+safeZoneH-_h)];
 private _g = _d ctrlCreate ["RscControlsGroupNoScrollbars",15551];_g ctrlSetPosition [_pos select 0,_pos select 1,_w,_h];_g ctrlCommit 0;
 private _make = {
  params ["_class","_id","_text","_x","_y","_cw","_ch",["_font",0.023]];
  private _c = _d ctrlCreate [_class,_id,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
  if (_class != "RscPicture") then {_c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor [0.94,0.91,0.8,1];};
  _c ctrlCommit 0;_c
 };
 ["RscPicture",15558,FIELDLINK_QPATH(jamming,ui\detector.paa),0,0,1,1] call _make;
 private _header = ["RscText",15552,"",0.19,0.075,0.62,0.12] call _make;
 _header ctrlSetTooltip "Drag to reposition the detector";
 ["RscText",-1,"SIGNAL TOOL",0.205,0.17,0.59,0.035,0.027] call _make;
 private _body = ["RscText",15553,"SCANNING...",0.205,0.218,0.59,0.04,0.025] call _make;
 _body ctrlSetBackgroundColor [0.4,0.28,0.08,0.65];_body ctrlSetTextColor [1,0.78,0.36,1];
 ["RscText",15555,"BEARING   ---",0.205,0.278,0.59,0.035,0.025] call _make;
 private _arrow = ["RscPicture",15554,"\A3\ui_f\data\map\markers\military\arrow2_CA.paa",0.425,0.393,0.15,0.1] call _make;
 _arrow ctrlSetTextColor [0.95,0.7,0.2,1];
 ["fieldlink_jamming_centeredText",15557,"Jammer Nearby",0.205,0.268,0.59,0.045,0.03] call _make;
 ["RscText",15556,"STRENGTH",0.205,0.625,0.59,0.035,0.022] call _make;
 for "_i" from 0 to 9 do {
  private _segment = ["RscText",15560+_i,"",0.21+_i*0.059,0.673,0.05,0.02] call _make;
  _segment ctrlSetBackgroundColor [0.22,0.23,0.18,1];
 };
 ["RscText",-1,"LIVE SIGNAL TRACKING",0.205,0.70,0.59,0.025,0.018] call _make;
 ["RscText",-1,"Arrow up: move straight ahead",0.205,0.725,0.59,0.025,0.018] call _make;
 if (!_hud) then {
  private _hack = ["fieldlink_jamming_button",15580,"HACK JAMMER",0.205,0.755,0.59,0.035,0.022] call _make;
  _hack ctrlAddEventHandler ["ButtonClick",{if (!isNil "fieldlink_fnc_beacon_toolApp") then {["home"] call fieldlink_fnc_beacon_toolApp;} else {["select"] call fieldlink_fnc_jamming_hackAction;};}];
  if (!(_d getVariable ["dragHandlers",false])) then {
   _d setVariable ["dragHandlers",true];
   _d displayAddEventHandler ["MouseButtonDown",{
    params ["_d","_button"];
    if (_button != 0) exitWith {};
    private _mouse = getMousePosition;
    private _p = ctrlPosition (_d displayCtrl 15551);
    private _rx = ((_mouse select 0)-(_p select 0))/(_p select 2);
    private _ry = ((_mouse select 1)-(_p select 1))/(_p select 3);
    if (_rx >= 0.19 && {_rx <= 0.81} && {_ry >= 0.075} && {_ry <= 0.195}) then {
     _d setVariable ["drag",[(_mouse select 0)-(_p select 0),(_mouse select 1)-(_p select 1)]];
    };
   }];
   _d displayAddEventHandler ["MouseButtonUp",{(_this select 0) setVariable ["drag",[]];}];
  };
  {
   _x params ["_label","_action","_px"];
   private _c = ["fieldlink_jamming_button",-1,_label,_px,0.80,0.178,0.038,0.02] call _make;
   _c setVariable ["action",_action];_c ctrlAddEventHandler ["ButtonClick",{
    private _c = _this select 0;private _a = _c getVariable "action";
    if (_a == "pin") then {(ctrlParent _c) closeDisplay 2;} else {[_a] call fieldlink_fnc_jamming_detector;};
   }];
  } forEach [["SIZE","minimize",0.205],["PIN","pin",0.41],["CLOSE","close",0.615]];
 };
};
private _offset = _d getVariable ["drag",[]];
if (!_hud && {_offset isNotEqualTo []}) then {
 private _mouse = getMousePosition;
 private _g = _d displayCtrl 15551;private _p = ctrlPosition _g;
 private _x = (((_mouse select 0)-(_offset select 0)) max safeZoneX) min (safeZoneX+safeZoneW-(_p select 2));
 private _y = (((_mouse select 1)-(_offset select 1)) max safeZoneY) min (safeZoneY+safeZoneH-(_p select 3));
 _g ctrlSetPosition [_x,_y];_g ctrlCommit 0;
 uiNamespace setVariable ["fieldlink_jamming_position",[_x,_y]];
};
if (missionNamespace getVariable ["fieldlink_jamming_hackView",false]) exitWith {[_d] call fieldlink_fnc_jamming_hackDraw;["layout","SignalTool",_d,[_hud,"hack"]] call FIELDLINK_FUNC(main,uiProvider);};
if (!_hud) then {
 private _target = missionNamespace getVariable ["fieldlink_jamming_hackCandidate",objNull];
 private _goal = [player,_target] call fieldlink_fnc_jamming_hackGoal;
 (_d displayCtrl 15580) ctrlShow (_goal != "" || {!isNil "fieldlink_fnc_beacon_toolApp"});
 (_d displayCtrl 15580) ctrlSetText (switch (_goal) do {case "disable": {"HACK RELAY TOWER"};case "restore": {"RESTORE RELAY TOWER"};case "intel": {"RECOVER COMMUNICATION INTEL"};default {"HACK JAMMER"};});
 if (!isNil "fieldlink_fnc_beacon_toolApp") then {(_d displayCtrl 15580) ctrlSetText "HOME";};
};
private _r = missionNamespace getVariable ["fieldlink_jamming_reading",[]];
private _bearing = _r param [0,-1];
private _valid = count _r == 4 && {_bearing >= 0} && {serverTime-(_r select 2) <= 2};
private _near = _valid && {_r select 3};
private _strength = if (_valid) then {(_r select 1) max 0 min 1} else {0};
(_d displayCtrl 15553) ctrlSetText (if (count _r == 0) then {"SCANNING..."} else {["NO SIGNAL","SIGNAL DETECTED"] select _valid});
(_d displayCtrl 15555) ctrlSetText (if (_valid) then {format ["BEARING   %1 deg",round _bearing]} else {"BEARING   ---"});
(_d displayCtrl 15556) ctrlSetText format ["SIGNAL STRENGTH   %1%%",round (_strength*100)];
for "_i" from 0 to 9 do {
 (_d displayCtrl (15560+_i)) ctrlSetBackgroundColor ([[0.22,0.23,0.18,1],[1,0.67,0.17,1]] select (_strength*10 > _i));
};
private _arrow = _d displayCtrl 15554;
_arrow ctrlShow (_valid && {!_near});
(_d displayCtrl 15555) ctrlShow (!_near);
private _nearby = _d displayCtrl 15557;
_nearby ctrlShow _near;
_nearby ctrlSetTextColor [1,0.78,0.36,0.55+0.45*(0.5+0.5*sin (diag_tickTime*120))];
private _last = _d getVariable ["bearing",_bearing];
private _dt = (diag_tickTime-(_d getVariable ["bearingTime",diag_tickTime])) max 0 min 0.1;
private _delta = (_bearing-_last+540) mod 360-180;
private _smooth = if (_valid) then {(_last+_delta*(1-exp (-12*_dt))+360) mod 360} else {_bearing};
_d setVariable ["bearing",_smooth];_d setVariable ["bearingTime",diag_tickTime];
// Smooth the sampled world bearing, then subtract facing each frame so turning
// responds immediately, independently of the server scan interval.
private _relative = (_smooth - getDir player + 360) mod 360;
_arrow ctrlSetAngle [_relative,0.5,0.5];

["layout","SignalTool",_d,[_hud,"jammer"]] call FIELDLINK_FUNC(main,uiProvider);
