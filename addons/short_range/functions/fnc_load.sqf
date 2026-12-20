#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_display"];
_display setVariable ["fieldlink_uiItem",FIELDLINK_VAR(radios,selected)];
private _base = ([FIELDLINK_VAR(radios,selected)] call FIELDLINK_FUNC(radios,base));
_display setVariable [FIELDLINK_QVAR(radios,panelBase),_base];
if (_base == FIELDLINK_LR_BASE) exitWith {[_display] call FIELDLINK_FUNC(long_range,load);};
private _h = safeZoneH * 0.97;
private _w = _h * (pixelW / pixelH);
private _left = safeZoneX + safeZoneW / 2 - _w / 2;
private _top = safeZoneY + safeZoneH * 0.015;
private _picture = _display ctrlCreate ["RscPicture",-1];
_picture ctrlSetPosition [_left,_top,_w,_h];
_picture ctrlSetText (["value","srTexture",FIELDLINK_QPATH(short_range,ui\radio_152.paa)] call FIELDLINK_FUNC(main,theme));
_picture setVariable ["fieldlink_uiRole","frame"];
_picture ctrlCommit 0;
private _label = _display ctrlCreate ["RscStructuredText",FIELDLINK_RADIO_LABEL];
_label ctrlSetPosition [_left + _w * 0.395,_top + _h * 0.481,_w * 0.20,_h * 0.017];
_label ctrlSetBackgroundColor [0,0,0,0];
_label ctrlCommit 0;
private _screen = _display ctrlCreate ["RscStructuredText",FIELDLINK_RADIO_SCREEN];
_screen ctrlSetPosition [_left + _w * 0.398,_top + _h * 0.437,_w * 0.192,_h * 0.060];
_screen ctrlSetBackgroundColor [0,0,0,0]; _screen ctrlCommit 0;
private _edit = _display ctrlCreate ["RscEdit",FIELDLINK_RADIO_EDIT];
_edit ctrlSetPosition [_left + _w * 0.4,_top + _h * 0.499,_w * 0.184,_h * 0.025];
_edit ctrlSetBackgroundColor [0,0,0,0];
_edit ctrlSetTextColor (["color","radioInk",[0.06,0.12,0,1]] call FIELDLINK_FUNC(main,theme));
_edit ctrlSetFont (["value","radioFont","EtelkaMonospacePro"] call FIELDLINK_FUNC(main,theme));
_edit ctrlSetFontHeight (_h * 0.018);
_edit ctrlSetTooltip "Channel: 100.0 to 512.0. Fourth digit inserts the decimal after three digits. Code: four digits. ENT applies.";
_edit ctrlCommit 0;
_edit ctrlAddEventHandler ["KeyDown",{
    if ((_this select 1) in [28,156]) exitWith {["enter",0] call FIELDLINK_FUNC(short_range,action); true};
    false
}];
_edit ctrlAddEventHandler ["KeyUp",{["normalize"] call FIELDLINK_FUNC(short_range,action); false}];
_display setVariable [FIELDLINK_QVAR(short_range,slot),FIELDLINK_VAR(radios,debugSlot) - 1];
_display setVariable [FIELDLINK_QVAR(short_range,codeMode),false];
_display setVariable [FIELDLINK_QVAR(short_range,state),+(FIELDLINK_VAR(radios,clientStates) get FIELDLINK_VAR(radios,selected))];
private _buttons = [
    ["primary",0.389844,0.570312,0.060156,0.032813,"Edit primary channel"],
    ["additional",0.461719,0.570312,0.060156,0.032813,"Edit additional channel"],
    ["code",0.532031,0.570312,0.060156,0.032813,"Left: edit selected channel code. Right: toggle code protection."],
    ["enter",0.396875,0.629687,0.053906,0.035156,"Confirm with ENT"],
    ["clear",0.534375,0.629687,0.053906,0.035156,"Clear pending input only"],
    ["up",0.460938,0.612500,0.060937,0.033594,"Next channel (ENT applies)"],
    ["down",0.460938,0.650000,0.060937,0.033594,"Previous channel (ENT applies)"],
    ["volume",0.539062,0.242969,0.052344,0.042188,"Left: volume down. Right: volume up."],
    ["radio",0.461719,0.233594,0.061719,0.051562,"Left/right: switch active carried radio"],
    ["1",0.396875,0.691406,0.057813,0.031250,"1"],["2",0.461719,0.691406,0.057813,0.031250,"2"],["3",0.528906,0.691406,0.057813,0.031250,"3"],
    ["4",0.396875,0.727344,0.057813,0.031250,"4"],["5",0.461719,0.727344,0.057813,0.031250,"5"],["6",0.528906,0.727344,0.057813,0.031250,"6"],
    ["7",0.396875,0.763281,0.057813,0.031250,"7"],["8",0.461719,0.763281,0.057813,0.031250,"8"],["9",0.528906,0.763281,0.057813,0.031250,"9"],
    [".",0.396875,0.799219,0.057813,0.031250,"Decimal point"],["0",0.461719,0.799219,0.057813,0.031250,"0"],["protect",0.528906,0.799219,0.057813,0.031250,"Toggle selected channel code protection"]
];
{
    _x params ["_action","_xPos","_yPos","_width","_height","_tooltip"];
    private _control = _display ctrlCreate [FIELDLINK_QVAR(short_range,button),-1];
    _control ctrlSetPosition [_left+_w*_xPos,_top+_h*_yPos,_w*_width,_h*_height];
    _control ctrlSetTooltip _tooltip;
    _control setVariable [FIELDLINK_QVAR(short_range,action),_action];
    _control setVariable ["fieldlink_uiRole","action:"+_action];
    _control ctrlAddEventHandler ["MouseButtonDown",{
        params ["_control","_button"];
        [_control getVariable FIELDLINK_QVAR(short_range,action),_button] call FIELDLINK_FUNC(short_range,action);
        true
    }];
    _control ctrlCommit 0;
} forEach _buttons;
private _ear = _display ctrlCreate [FIELDLINK_QVAR(radios,screenButton),FIELDLINK_RADIO_EAR];
_ear ctrlSetPosition [_left+_w*0.4,_top+_h*0.526,_w*0.1,_h*0.016];
_ear ctrlSetBackgroundColor [0,0,0,0];
_ear ctrlSetTextColor [0.06,0.12,0,1];
_ear ctrlSetFontHeight (_h*0.016);
_ear ctrlAddEventHandler ["ButtonClick",{["ear"] call FIELDLINK_FUNC(short_range,action);}];
_ear ctrlCommit 0;
private _speaker = _display ctrlCreate [FIELDLINK_QVAR(radios,screenButton),FIELDLINK_RADIO_SPEAKER];
_speaker ctrlSetPosition [_left+_w*0.5,_top+_h*0.526,_w*0.09,_h*0.016];
_speaker ctrlSetBackgroundColor [0,0,0,0];
_speaker ctrlSetTextColor [0.06,0.12,0,1];
_speaker ctrlSetFontHeight (_h*0.016);
_speaker ctrlAddEventHandler ["ButtonClick",{["speaker"] call FIELDLINK_FUNC(short_range,action);}];
_speaker ctrlCommit 0;
// onLoad already supplies the display, before findDisplay reliably resolves it.
[true,_display] call FIELDLINK_FUNC(short_range,render);

["init",_display,"fieldlink_152_panelPosition",[_left+_w*0.33,_top,_w*0.30,_h],[_left+_w*0.365,_top+_h*0.29,_w*0.25,_h*0.12]] call FIELDLINK_FUNC(main,panelDrag);

["init",_display,_picture,"SR"] call FIELDLINK_FUNC(radios,programmer);

["layout","SR",_display,[]] call FIELDLINK_FUNC(main,uiProvider);
