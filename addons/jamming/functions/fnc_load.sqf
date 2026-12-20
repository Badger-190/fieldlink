#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d"];
_d setVariable ["curatorPanel",uiNamespace getVariable ["fieldlink_jamming_curatorPanel",false]];
private _obj = uiNamespace getVariable ["fieldlink_jamming_object",objNull];
_d setVariable ["jammerObject",_obj];
private _s = uiNamespace getVariable ["fieldlink_jamming_openState",_obj getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false]]];
_d setVariable ["directional",_s select 7];_d setVariable ["bearing",_s select 3];
// Preserve the 3:2 artwork in physical screen pixels at every UI scale.
private _h = safeZoneH*0.9;
private _w = _h*(pixelW/pixelH)*1.5;
if (_w > safeZoneW*0.96) then {_w = safeZoneW*0.96;_h = _w/(pixelW/pixelH)/1.5;};
private _left = safeZoneX+(safeZoneW-_w)/2;private _top = safeZoneY+(safeZoneH-_h)/2;
private _make = {
 params ["_type","_id","_text","_px","_py","_pw","_ph",["_size",0.023]];
 private _c = _d ctrlCreate [_type,_id];_c ctrlSetPosition [_left+_px*_w,_top+_py*_h,_pw*_w,_ph*_h];
 _c ctrlSetText _text;
 if (!(_type in ["RscPicture","RscMapControl","RscProgress","RscXSliderH"])) then {
  _c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_size);_c ctrlSetTextColor [0.94,0.91,0.8,1];
 };
 _c ctrlCommit 0;_c
};
["RscPicture",-1,FIELDLINK_QPATH(jamming,ui\jammer.paa),0,0,1,1] call _make;
["RscText",-1,"/  JAMMER CONTROL",0.29,0.024,0.66,0.052,0.04] call _make;
["RscText",-1,"STATUS",0.043,0.115,0.12,0.045] call _make;
private _status = ["RscText",15501,"STANDBY",0.173,0.115,0.194,0.045] call _make;
_status ctrlSetBackgroundColor [0.45,0.31,0.08,0.8];
private _button = {
 params ["_id","_text","_action","_px","_py","_pw","_ph"];
 private _c = ["fieldlink_jamming_button",_id,_text,_px,_py,_pw,_ph] call _make;
 _c setVariable ["action",_action];_c ctrlAddEventHandler ["ButtonClick",{[(_this select 0) getVariable "action"] call fieldlink_fnc_jamming_action;}];_c
};
[15503,"MODE: OMNI","mode",0.043,0.18,0.324,0.05] call _button;
["RscText",-1,"CHANNEL BAND",0.043,0.251,0.324,0.035] call _make;
[15504,"FULL","full",0.043,0.3,0.1,0.047] call _button;
[15505,"LONG","long",0.155,0.3,0.1,0.047] call _button;
[15506,"SHORT","short",0.267,0.3,0.1,0.047] call _button;
["RscText",-1,"FROM",0.043,0.365,0.065,0.045,0.02] call _make;
private _from = ["fieldlink_jamming_edit",15507,[_s select 4] call FIELDLINK_FUNC(radios,formatChannel),0.11,0.365,0.095,0.045] call _make;
["RscText",-1,"TO",0.225,0.365,0.04,0.045,0.02] call _make;
private _to = ["fieldlink_jamming_edit",15508,[_s select 5] call FIELDLINK_FUNC(radios,formatChannel),0.267,0.365,0.1,0.045] call _make;
{_x ctrlAddEventHandler ["KeyUp",{["preview"] call fieldlink_fnc_jamming_action;}];} forEach [_from,_to];
["RscText",15509,"RANGE (km): 0.5 to 10",0.043,0.438,0.23,0.045,0.021] call _make;
private _range = ["fieldlink_jamming_edit",15510,str ((_s select 2)/1000),0.28,0.438,0.087,0.045] call _make;
_range ctrlAddEventHandler ["KeyUp",{["preview"] call fieldlink_fnc_jamming_action;}];
private _slider = ["RscXSliderH",15516,"",0.047,0.5,0.316,0.027] call _make;
_slider ctrlSetActiveColor [1,0.72,0.23,1];_slider ctrlSetTextColor [0.8,0.6,0.2,1];
_slider sliderSetRange [0.5,20];_slider sliderSetSpeed [0.1,1];
_slider ctrlAddEventHandler ["SliderPosChanged",{
 params ["_slider","_value"];
 if ((ctrlParent _slider) getVariable ["syncing",false]) exitWith {};
 ((ctrlParent _slider) displayCtrl 15510) ctrlSetText ((_value max 0.5) toFixed 1);
 ["preview"] call fieldlink_fnc_jamming_action;
}];
["RscText",-1,"DIRECTION",0.043,0.55,0.324,0.04] call _make;
{
 _x params ["_label","_bearing","_xPos","_yPos"];
 [15520+_forEachIndex,_label,str _bearing,_xPos,_yPos,0.085,0.045] call _button;
} forEach [["NW",315,0.052,0.611],["N",0,0.163,0.611],["NE",45,0.274,0.611],["W",270,0.052,0.672],["E",90,0.274,0.672],["SW",225,0.052,0.733],["S",180,0.163,0.733],["SE",135,0.274,0.733]];
["RscText",15511,"",0.043,0.794,0.324,0.03,0.019] call _make;
["RscText",-1,"COVERAGE PREVIEW",0.41,0.112,0.55,0.034] call _make;
private _map = ["RscMapControl",15512,"",0.406,0.155,0.563,0.668] call _make;
_map ctrlAddEventHandler ["Draw",{_this call fieldlink_fnc_jamming_map;}];
_map ctrlMapAnimAdd [0,0.3,getPosATL _obj];ctrlMapAnimCommit _map;
private _start = [15513,"INITIATE JAMMING","start",0.04,0.891,0.325,0.058] call _button;
_start ctrlSetBackgroundColor [0.22,0.34,0.12,0.95];
["RscText",-1,"30-SECOND WARM-UP",0.391,0.875,0.25,0.035,0.019] call _make;
["RscProgress",15502,"",0.394,0.925,0.23,0.013] call _make;
[15514,"STOP","stop",0.651,0.891,0.11,0.058] call _button;
[15515,"CLOSE SCREEN","close",0.789,0.891,0.17,0.058] call _button;
[_d,_s] call fieldlink_fnc_jamming_syncDisplay;

["layout","Jammer",_d,[_obj]] call FIELDLINK_FUNC(main,uiProvider);
