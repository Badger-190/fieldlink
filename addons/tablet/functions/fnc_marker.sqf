#include "..\script_component.hpp"
disableSerialization;
params ["_mode",["_pos",[]],["_anchor",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d) exitWith {};
if (_mode == "cancel") exitWith {{ctrlDelete _x;} forEach (_d getVariable ["markerControls",[]]); _d setVariable ["markerControls",[]];};
private _payload = [_pos,0,"",-1,0,-1,0];
if (_mode == "edit") then {
 private _id = _d getVariable ["selected",-1];
 private _i = (fieldlink_tablet_data select 1) findIf {(_x select 0) == _id};
 if (_i >= 0) then {
  private _r = (fieldlink_tablet_data select 1) select _i;
  _payload = [_r select 2,_r select 3,_r select 4,_r select 5,_r select 9,_r select 0,_r select 10];
 };
};
if ((_payload select 0) isEqualTo []) exitWith {["status","Select a shared marker first."] call fieldlink_fnc_tablet_web;};
["cancel"] call fieldlink_fnc_tablet_marker;
_d setVariable ["markerPayload",_payload];

private _map = _d displayCtrl 17810;
if (isNull _map) exitWith {};
(_d getVariable "rect") params ["_left","_top","_w","_h"];
// Freeze the world position at the double-click. Menu movement never retargets it.
if (_anchor isEqualTo []) then {_anchor = _map ctrlMapWorldToScreen (_payload select 0);};
private _bounds = ctrlPosition _map;
_bounds params ["_mapX","_mapY","_mapW","_mapH"];
if (count _anchor != 2) then {_anchor = [_mapX+_mapW/2,_mapY+_mapH/2];};
private _menuW = _w*.29; private _menuH = _h*.37;
private _menuX = ((_anchor select 0) max _mapX) min (_mapX+_mapW-_menuW);
private _menuY = ((_anchor select 1) max _mapY) min (_mapY+_mapH-_menuH);
_d setVariable ["markerGrid",[_payload select 0] call fieldlink_fnc_tablet_grid];
private _browser = ["create",[17860,[_menuX,_menuY,_menuW,_menuH],"marker"]] call fieldlink_fnc_tablet_web;
_d setVariable ["markerControls",[_browser]];
ctrlSetFocus _browser;
