#include "\z\fieldlink\addons\main\script_function.hpp"
// One typed outbound message for HTML or native controls. Never decode JS into data.
disableSerialization;
params ["_control","_screen","_method",["_arguments",[]]];
if (isNull _control || {!(_screen in ["Tablet","Phone"])} || {!(_arguments isEqualType [])}) exitWith {false};
if (_control getVariable ["fieldlink_nativeFunction",""] != "") exitWith {
 ["message",_control,[_method,_arguments]] call FIELDLINK_FUNC(main,uiSurface)
};
if (_method == "" || {(toArray _method findIf {!((_x >= 65 && {_x <= 90}) || {_x >= 97 && {_x <= 122}} || {_x >= 48 && {_x <= 57}} || {_x == 95})}) >= 0}) exitWith {false};
private _encode = {
 params ["_v"];
 if (_v isEqualType "") exitWith {"String.fromCodePoint(..."+str toArray _v+")"};
 if (_v isEqualType []) exitWith {"["+((_v apply {[_x] call _encode}) joinString ",")+"]"};
 if (_v isEqualType true) exitWith {["false","true"] select _v};
 if (_v isEqualType 0) exitWith {str _v};"null"
};
private _object = ["Phone","Fieldlink"] select (_screen == "Tablet");
private _js = "window."+_object+"&&window."+_object+"."+_method+"("+((_arguments apply {[_x] call _encode}) joinString ",")+");";
private _bridge = missionNamespace getVariable [["fieldlink_phone_browserAction","fieldlink_tablet_browserAction"] select (_screen == "Tablet"),{}];
[_control,["ExecJS",_js]] call _bridge;
true
