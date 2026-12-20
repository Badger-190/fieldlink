#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_reset",false],["_display",displayNull]];
if (isNull _display) then {_display = findDisplay FIELDLINK_RADIO_IDD;};
if (isNull _display) exitWith {};
private _s = _display getVariable FIELDLINK_QVAR(short_range,state);
private _themeFont = ["value","radioFont","EtelkaMonospacePro"] call FIELDLINK_FUNC(main,theme);
private _labelFont = ["value","radioFont","RobotoCondensedBold"] call FIELDLINK_FUNC(main,theme);
private _themeInk = ["value","radioInk","#102000"] call FIELDLINK_FUNC(main,theme);
{private _c = _display displayCtrl _x;_c ctrlSetFont _themeFont;_c ctrlSetTextColor (["color","radioInk",[0.06,0.12,0,1]] call FIELDLINK_FUNC(main,theme));} forEach [FIELDLINK_RADIO_EAR,FIELDLINK_RADIO_SPEAKER];
private _name = ([FIELDLINK_VAR(radios,selected)] call FIELDLINK_FUNC(radios,name));
(_display displayCtrl FIELDLINK_RADIO_LABEL) ctrlSetStructuredText parseText format ["<t align='center' font='%2' color='%3' shadow='0' size='0.55'>%1</t>",_name,_labelFont,_themeInk];
private _slot = _display getVariable FIELDLINK_QVAR(short_range,slot);
private _code = _display getVariable FIELDLINK_QVAR(short_range,codeMode);
(_display displayCtrl FIELDLINK_RADIO_EAR) ctrlSetText ("EAR " + (["BOTH","LEFT","RIGHT"] select (_s select (7+_slot))));
(_display displayCtrl FIELDLINK_RADIO_SPEAKER) ctrlSetText (["HEADSET","SPKR"] select (_s select 9));
private _protected = _s select ([2,4] select _slot);
private _text = format ["<t font='%7' color='%8' size='0.7'>%1PRI %2<br/>%3ADD %4<br/>CODE %5  VOL %6</t>",[">",""] select (_slot != 0),[_s select 0] call FIELDLINK_FUNC(radios,formatChannel),[">",""] select (_slot != 1),[_s select 1] call FIELDLINK_FUNC(radios,formatChannel),["OFF","ON"] select _protected,_s select 6,_themeFont,_themeInk];
(_display displayCtrl FIELDLINK_RADIO_SCREEN) ctrlSetStructuredText parseText _text;
if (_reset) then {
    (_display displayCtrl FIELDLINK_RADIO_EDIT) ctrlSetText (if (_code) then {_s select ([3,5] select _slot)} else {[_s select _slot] call FIELDLINK_FUNC(radios,formatChannel)});
};
(_display displayCtrl FIELDLINK_RADIO_SCREEN) ctrlSetTooltip format ["%1 | %2 input | Code protection applies to the selected channel.",FIELDLINK_VAR(radios,selected),["Channel","Four-digit code"] select _code];

(_display displayCtrl FIELDLINK_RADIO_EDIT) ctrlSetTooltip format ["Frequency: 30.0 to %1 in steps of 0.1. Code: four digits. ENT applies.",[[FIELDLINK_VAR(radios,selected)] call FIELDLINK_FUNC(radios,maxChannel)] call FIELDLINK_FUNC(radios,formatChannel)];
