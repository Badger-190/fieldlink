#include "\z\fieldlink\addons\main\script_function.hpp"
// Recover a custom browser document that fails its device ready handshake.
disableSerialization;
params ["_control","_stockPath","_bridge","_screen"];
private _id = ["effective",_screen] call FIELDLINK_FUNC(main,uiProvider);
if (_id == "") exitWith {};
private _path = getText (configFile >> "CfgFieldlinkUIProviders" >> _id >> _screen >> "document");
if (_path == "" || {!fileExists _path} || {loadFile _path == ""}) exitWith {};
[{
 disableSerialization;params ["_control","_stockPath","_bridge"];
 if (isNull _control || {_control getVariable ["ready",false]}) exitWith {};
 private _fn = missionNamespace getVariable [_bridge,{}];
 [_control,["OpenDataAsURL",loadFile _stockPath]] call _fn;
 [{"Fieldlink UI provider: browser handshake timed out; restored stock document"}] call FIELDLINK_FUNC(main,rptLog);
},[_control,_stockPath,_bridge],8] call CBA_fnc_waitAndExecute;
