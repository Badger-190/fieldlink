#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_display",displayNull,[displayNull]]];
if (isNull _display) then {_display = findDisplay FIELDLINK_PHONE_IDD;};
if (isNull _display) exitWith {};
private _page = FIELDLINK_VAR(phone,page);
private _rows = [];
switch (_page) do {
 case "home": {_rows = [["directory","Calls"],["snake","Snake"],["missed",format ["Missed calls (%1)",count FIELDLINK_VAR(phone,missedCalls)]],["settings","Settings"]];};
 case "directory": {{if ((_x select 0) != netId player) then {_rows pushBack [_x select 0,format ["%1  %2",_x select 1,_x select 2]];};} forEach FIELDLINK_VAR(phone,directory);};
 case "missed": {_rows = FIELDLINK_VAR(phone,missedCalls) apply {[_x select 0,format ["%1  %2",_x select 2,_x select 3]]};};
};
// Preserve the selected identity when an online directory changes.
private _oldRows = FIELDLINK_VAR(phone,rows);
private _index = FIELDLINK_VAR(phone,selection);
if (_page == (_display getVariable ["page",""]) && {_index < count _oldRows} && {_index >= 0}) then {
 private _id = (_oldRows select _index) select 0;
 private _found = _rows findIf {(_x select 0) isEqualTo _id}; if (_found >= 0) then {_index = _found;};
};
FIELDLINK_VAR(phone,selection) = _index max 0 min ((count _rows-1) max 0);
FIELDLINK_VAR(phone,rows) = _rows; _display setVariable ["page",_page];
private _call = FIELDLINK_VAR(phone,call);
private _heading = format ["FIELDLINK | %1",FIELDLINK_VAR(phone,number)];
if (FIELDLINK_VAR(phone,dial) != "") then {_heading = "DIAL: "+FIELDLINK_VAR(phone,dial);};
if (_call isNotEqualTo []) then {_heading = format ["%1: %2",toUpper (_call select 0),_call param [5,"Caller"]];};
private _snake = [FIELDLINK_VAR(phone,snake),missionNamespace getVariable [FIELDLINK_QVAR(phone,food),[10,7]],FIELDLINK_VAR(phone,score),FIELDLINK_VAR(phone,highScore),FIELDLINK_VAR(phone,paused),FIELDLINK_VAR(phone,over)];
private _bindings = [];
{
 _x params ["_name","_action"];
 private _entry = [FIELDLINK_NAME,_name] call CBA_fnc_getKeybind;
 if (!isNil "_entry") then {{_bindings pushBack [_x select 0,_x select 1,_action];} forEach (_entry select 8);};
} forEach [["snakeUp","up"],["snakeDown","down"],["snakeLeft","left"],["snakeRight","right"],["snakePause","pause"]];
["state",_display,[_page,_heading,_rows,FIELDLINK_VAR(phone,selection),FIELDLINK_VAR(phone,prefs),_snake,_bindings,_call isNotEqualTo [] && {(_call select 0) == "ring"}]] call FIELDLINK_FUNC(phone,web);
