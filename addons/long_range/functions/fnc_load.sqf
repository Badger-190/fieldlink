#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_display"];
_display setVariable ["fieldlink_uiItem",FIELDLINK_VAR(radios,selected)];
private _h = safeZoneH * 0.70;
private _w = _h * (pixelW / pixelH) * 2;
if (_w > safeZoneW * 0.96) then {_w = safeZoneW * 0.96;_h = _w / (pixelW / pixelH) / 2;};
private _left = safeZoneX + safeZoneW / 2 - _w / 2;
private _top = safeZoneY + (safeZoneH - _h) / 2;
private _picture = _display ctrlCreate ["RscPicture",-1];
_picture ctrlSetPosition [_left,_top,_w,_h];
_picture ctrlSetText (["value","lrTexture",FIELDLINK_QPATH(long_range,ui\radio_lr.paa)] call FIELDLINK_FUNC(main,theme));
_picture setVariable ["fieldlink_uiRole","frame"];
_picture ctrlCommit 0;
private _label = _display ctrlCreate ["RscStructuredText",FIELDLINK_RADIO_LABEL];
_label ctrlSetPosition [_left + _w * 0.18,_top + _h * 0.57,_w * 0.28,_h * 0.035];
_label ctrlSetBackgroundColor [0,0,0,0];
_label ctrlCommit 0;
private _screen = _display ctrlCreate ["RscStructuredText",FIELDLINK_RADIO_SCREEN];
_screen ctrlSetPosition [_left + _w * 0.18,_top + _h * 0.475,_w * 0.28,_h * 0.16];
_screen ctrlSetBackgroundColor [0,0,0,0]; _screen ctrlCommit 0;
private _edit = _display ctrlCreate ["RscEdit",FIELDLINK_RADIO_EDIT];
_edit ctrlSetPosition [_left + _w * 0.185,_top + _h * 0.65,_w * 0.27,_h * 0.035];
_edit ctrlSetBackgroundColor [0,0,0,0];
_edit ctrlSetTextColor (["color","radioInk",[0.06,0.12,0,1]] call FIELDLINK_FUNC(main,theme));
_edit ctrlSetFont (["value","radioFont","EtelkaMonospacePro"] call FIELDLINK_FUNC(main,theme));
_edit ctrlSetFontHeight (_h * 0.018);
_edit ctrlSetTooltip "Channel: 30.0 to 99.9. Fourth digit inserts the decimal after three digits. Code: four digits. ENT applies.";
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
    ["primary",0.146484,0.765625,0.076660,0.075195,"Edit primary channel"],
    ["additional",0.233887,0.765625,0.079102,0.075195,"Edit additional channel"],
    ["code",0.323730,0.765625,0.079590,0.075195,"Edit code; right click toggles protection"],
    ["protect",0.415039,0.765625,0.082031,0.075195,"Toggle selected channel code protection"],
    ["volume",0.520996,0.253906,0.077148,0.154297,"Left: volume down. Right: volume up."],
    ["radio",0.675781,0.270508,0.071289,0.142578,"Switch carried long-range radio"],
    ["enter",0.551758,0.750977,0.190430,0.081055,"ENT: confirm input"],
    ["1",0.552246,0.447266,0.052734,0.062500,"1"],
    ["2",0.621582,0.447266,0.052734,0.062500,"2"],
    ["3",0.689453,0.447266,0.052734,0.062500,"3"],
    ["4",0.552246,0.521484,0.052734,0.062500,"4"],
    ["5",0.621582,0.521484,0.052734,0.062500,"5"],
    ["6",0.689453,0.521484,0.052734,0.062500,"6"],
    ["7",0.552246,0.595703,0.052734,0.062500,"7"],
    ["8",0.621582,0.595703,0.052734,0.062500,"8"],
    ["9",0.689453,0.595703,0.052734,0.062500,"9"],
    [".",0.552246,0.669922,0.052734,0.062500,"."],
    ["0",0.621582,0.669922,0.052734,0.062500,"0"],
    ["clear",0.689453,0.669922,0.052734,0.062500,"Clear pending input"]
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
_ear ctrlSetPosition [_left+_w*0.18,_top+_h*0.61,_w*0.14,_h*0.03];
_ear ctrlSetBackgroundColor [0,0,0,0];
_ear ctrlSetTextColor [0.06,0.12,0,1];
_ear ctrlSetFontHeight (_h*0.026);
_ear ctrlAddEventHandler ["ButtonClick",{["ear"] call FIELDLINK_FUNC(short_range,action);}];
_ear ctrlCommit 0;
private _speaker = _display ctrlCreate [FIELDLINK_QVAR(radios,screenButton),FIELDLINK_RADIO_SPEAKER];
_speaker ctrlSetPosition [_left+_w*0.32,_top+_h*0.61,_w*0.14,_h*0.03];
_speaker ctrlSetBackgroundColor [0,0,0,0];
_speaker ctrlSetTextColor [0.06,0.12,0,1];
_speaker ctrlSetFontHeight (_h*0.026);
_speaker ctrlAddEventHandler ["ButtonClick",{["speaker"] call FIELDLINK_FUNC(short_range,action);}];
_speaker ctrlCommit 0;
// onLoad already supplies the display, before findDisplay reliably resolves it.
[true,_display] call FIELDLINK_FUNC(short_range,render);

["init",_display,_picture,"LR"] call FIELDLINK_FUNC(radios,programmer);

["layout","LR",_display,[]] call FIELDLINK_FUNC(main,uiProvider);
