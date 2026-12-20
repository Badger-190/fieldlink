#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_display"];
private _h = safeZoneH * 0.94;
private _w = _h * (pixelW / pixelH) * (2/3);
private _x = safeZoneX + (safeZoneW - _w) / 2;
private _y = safeZoneY + safeZoneH * 0.03;
private _shell = _display ctrlCreate ["RscPicture",-1];
// Square texture has one-sixth padding at each side; controls use the handset canvas.
_shell ctrlSetPosition [_x-_w*0.25,_y,_w*1.5,_h];
_shell ctrlSetText FIELDLINK_QPATH(phone,ui\phone.paa);
_shell setVariable ["fieldlink_uiRole","frame"];
_shell ctrlCommit 0;
["create",_display,[_x+_w*0.29,_y+_h*0.183,_w*0.42,_h*0.257]] call FIELDLINK_FUNC(phone,web);
{
    _x params ["_action","_caption","_left","_top","_width","_height"];
    private _idc = switch (_action) do {case "open": {FIELDLINK_PHONE_OPEN};case "call": {FIELDLINK_PHONE_CALL};case "end": {FIELDLINK_PHONE_END};default {-1};};
    private _button = _display ctrlCreate [FIELDLINK_QVAR(phone,button),_idc];
    _button ctrlSetText "";
    _button ctrlSetTooltip _caption;
    _button setVariable [FIELDLINK_QVAR(phone,action),_action];
    _button setVariable ["fieldlink_uiRole","action:"+_action];
    _button ctrlAddEventHandler ["ButtonClick",{
        private _action = (_this select 0) getVariable FIELDLINK_QVAR(phone,action);
        if (FIELDLINK_VAR(phone,page) != "snake" || {!(_action in ["up","down"])}) then {[_action] call FIELDLINK_FUNC(phone,action);};
    }];
    // Origin is supplied below through the enclosing scope.
    _button ctrlSetPosition [safeZoneX+(safeZoneW-_w)/2+_w*_left,_y+_h*_top,_w*_width,_h*_height];
    _button ctrlSetBackgroundColor [0,0,0,0];
    _button ctrlCommit 0;
} forEach [
    ["open","Open",0.263672,0.512370,0.138672,0.052734],["back","Back",0.596680,0.512370,0.139648,0.052734],
    ["call","Call",0.268555,0.582682,0.138672,0.064453],["end","End",0.595703,0.582682,0.139648,0.064453],
    ["up","^",0.425781,0.518229,0.151367,0.065104],["down","v",0.425781,0.583984,0.151367,0.065104]
];
_display displayAddEventHandler ["KeyDown",{
    params ["_display","_key","_shift","_ctrl","_alt"];
    if (FIELDLINK_VAR(phone,page) != "snake") exitWith {false};
    if (_display getVariable [str _key,false]) exitWith {true};
    private _handled = false;
    {
        _x params ["_binding","_action"];
        private _entry = [FIELDLINK_NAME,_binding] call CBA_fnc_getKeybind;
        if (!isNil "_entry" && {([_key,[_shift,_ctrl,_alt]] in (_entry select 8))}) exitWith {_display setVariable [str _key,true];[_action] call FIELDLINK_FUNC(phone,action);_handled = true;};
    } forEach [["snakeUp","up"],["snakeDown","down"],["snakeLeft","left"],["snakeRight","right"],["snakePause","pause"]];
    _handled
}];
_display displayAddEventHandler ["KeyUp",{params ["_display","_key"];_display setVariable [str _key,false];false}];
{
    private _button = _display ctrlCreate [FIELDLINK_QVAR(phone,button),-1];
    private _column = _forEachIndex mod 3;
    private _row = floor (_forEachIndex / 3);
    _button ctrlSetPosition [safeZoneX+(safeZoneW-_w)/2+_w*(([275,438,611] select _column)/1024),_y+_h*((1020+_row*102)/1536),_w*(142/1024),_h*(88/1536)];
    _button ctrlSetText "";
    _button ctrlSetBackgroundColor [0,0,0,0];
    _button setVariable [FIELDLINK_QVAR(phone,digit),_x];
    _button setVariable ["fieldlink_uiRole","digit:"+_x];
    _button ctrlAddEventHandler ["ButtonClick",{["digit",(_this select 0) getVariable FIELDLINK_QVAR(phone,digit)] call FIELDLINK_FUNC(phone,action);}];
    _button ctrlCommit 0;
} forEach ["1","2","3","4","5","6","7","8","9","*","0","#"];
[_display] call FIELDLINK_FUNC(phone,render);

["init",_display,"fieldlink_phone_panelPosition",[safeZoneX+(safeZoneW-_w)/2+_w*0.17,_y,_w*0.66,_h],[safeZoneX+(safeZoneW-_w)/2+_w*0.25,_y+_h*0.04,_w*0.5,_h*0.12]] call FIELDLINK_FUNC(main,panelDrag);

["layout","Phone",_display,[]] call FIELDLINK_FUNC(main,uiProvider);
