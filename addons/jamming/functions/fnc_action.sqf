#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_action",["_d",displayNull]];
if (isNull _d) then {_d = findDisplay 15500;};if (isNull _d) exitWith {};
private _obj = uiNamespace getVariable ["fieldlink_jamming_object",objNull];
if (_action == "close") exitWith {_d closeDisplay 2;};
if (_action == "stop") exitWith {["stop",_obj] call fieldlink_fnc_jamming_request;};
private _dir = _d getVariable ["directional",false];
switch (_action) do {
 case "mode": {_dir = !_dir;_d setVariable ["directional",_dir];(_d displayCtrl 15510) ctrlSetText (["5","10"] select _dir);};
 case "full": {(_d displayCtrl 15507) ctrlSetText "30";(_d displayCtrl 15508) ctrlSetText "512";};
 case "long": {(_d displayCtrl 15507) ctrlSetText "30";(_d displayCtrl 15508) ctrlSetText "99.9";};
 case "short": {(_d displayCtrl 15507) ctrlSetText "100";(_d displayCtrl 15508) ctrlSetText "512";};
 default {if (_action in ["0","45","90","135","180","225","270","315"]) then {_d setVariable ["bearing",parseNumber _action];};};
};
private _range = (parseNumber ctrlText (_d displayCtrl 15510))*1000;
private _max = [10000,20000] select _dir;
_d setVariable ["range",(_range max 500) min _max];
(_d displayCtrl 15503) ctrlSetText (["MODE: OMNI","MODE: DIRECTIONAL"] select _dir);
(_d displayCtrl 15509) ctrlSetText format ["RANGE (km): 0.5 to %1",_max/1000];
(_d displayCtrl 15511) ctrlSetText format ["BEARING  %1 deg",_d getVariable "bearing"];
_d setVariable ["syncing",true];
(_d displayCtrl 15516) sliderSetRange [0.5,_max/1000];
(_d displayCtrl 15516) sliderSetPosition ((_range/1000) max 0.5 min (_max/1000));
_d setVariable ["syncing",false];
private _bandLow = parseNumber ctrlText (_d displayCtrl 15507);
private _bandHigh = parseNumber ctrlText (_d displayCtrl 15508);
{
 _x params ["_id","_low","_high"];
 private _selected = _bandLow == _low && {_bandHigh == _high};
 (_d displayCtrl _id) ctrlSetBackgroundColor ([[0.14,0.15,0.12,0.9],[0.57,0.38,0.08,0.95]] select _selected);
} forEach [[15504,30,512],[15505,30,99.9],[15506,100,512]];
{
 (_d displayCtrl (15520+_forEachIndex)) ctrlSetBackgroundColor ([[0.14,0.15,0.12,0.9],[0.57,0.38,0.08,0.95]] select (_dir && {_x == (_d getVariable "bearing")}));
} forEach [315,0,45,270,90,225,180,135];
for "_id" from 15520 to 15527 do {(_d displayCtrl _id) ctrlEnable _dir;};
if (_action != "start") exitWith {};
private _band = [];
{
 private _text = ctrlText (_d displayCtrl _x);
 private _maxChannel = [FIELDLINK_RADIO_MAX_CHANNEL,FIELDLINK_LR_MAX_CHANNEL] select (parseNumber _text < 100);
 _band pushBack ([_text,_maxChannel] call FIELDLINK_FUNC(radios,channel));
} forEach [15507,15508];
if ((_band select 0) < 300 || {(_band select 1) < (_band select 0)} || {_range < 500} || {_range > _max}) exitWith {systemChat "Fieldlink: enter channels from 30 to 512 in steps of 0.1, and a valid range.";};
["start",_obj,[_dir,_range,_d getVariable "bearing",_band select 0,_band select 1]] call fieldlink_fnc_jamming_request;
