#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only by the authenticated tablet dispatcher.
params ["_unit","_action","_payload"];
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit} || {(_session param [0,objNull]) != _unit} || {(_session param [1,sideUnknown]) != _side}) exitWith {};
private _reply = {params ["_kind","_data"]; [_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
if (_action == "drawingSync") exitWith {
 private _known = _payload param [0,[],[[]]]; if (count _known > 1024) exitWith {};
 private _debrief = _payload param [1,false,[true]]; _unit setVariable ["fieldlink_tablet_mapDebrief",_debrief];
 private _visible = fieldlink_tablet_drawings select {if (_debrief) then {(_x select 1) == _side && {!(_x select 7)}} else {[_x,_side,group _unit] call FIELDLINK_FUNC(tablet,drawingVisible)}};
 private _rows = (_visible select {!((_x select 0) in _known)} select [0,8]) apply {[_x select 0,_x select 4,_x select 5,_x select 6,_x select 3]};
 ["drawings",[str _side,group _unit,_rows,_visible apply {_x select 0},count (_visible select {!((_x select 0) in _known)}) > 8,_debrief]] call _reply;
};
if (_action == "drawingAdd") exitWith {
 _payload params [["_scope","squad",[""]],["_stroke",[],[[]]],["_token","",[""]]];
 if (!(_scope in ["squad","side"]) || {!([_stroke,worldSize] call FIELDLINK_FUNC(tablet,drawingValidate))} || {count _token < 1} || {count _token > 100}) exitWith {};
 private _role = _session param [2,""];
 if (_role == "Battlefield Commander") then {_scope = "side";};
 if (_scope == "side" && {!(_role in ["Battlefield Commander","Platoon Leader"])}) exitWith {};
 private _duplicate = fieldlink_tablet_drawings findIf {(_x select 4) == _uid && {(_x select 8) == _token}};
 if (_duplicate >= 0) exitWith {};
 if (count fieldlink_tablet_drawings >= 1024) exitWith {["drawingError","Mission drawing limit reached. Existing drawings are retained."] call _reply;};
 fieldlink_tablet_drawingId = fieldlink_tablet_drawingId+1;
 fieldlink_tablet_drawings pushBack [fieldlink_tablet_drawingId,_side,group _unit,_scope,_uid,name _unit,_stroke,false,_token];
};
if (_action == "drawingUndo") then {
 private _id = _payload param [0,-1,[0]];
 private _i = fieldlink_tablet_drawings findIf {(_x select 0) == _id && {(_x select 4) == _uid} && {(_x select 1) == _side}};
 if (_i >= 0) then {(fieldlink_tablet_drawings select _i) set [7,true];};
};
