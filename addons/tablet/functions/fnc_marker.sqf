#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_pos",[]],["_anchor",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d) exitWith {};
if (_mode == "cancel") exitWith {{ctrlDelete _x;} forEach (_d getVariable ["markerControls",[]]); _d setVariable ["markerControls",[]]; (_d getVariable ["mapControl",controlNull]) ctrlEnable true;};
private _payload = [_pos,0,"",-1,0,-1,0];
if (_mode == "context" && {!(_d getVariable ["opsEdit",false])}) then {
 private _id = _d getVariable ["selected",-1];
 private _i = (fieldlink_tablet_data select 1) findIf {(_x select 0) == _id};
 if (_i >= 0) then {
  private _r = (fieldlink_tablet_data select 1) select _i;
  _d setVariable ["markerCanEdit",(_r select 6) == getPlayerUID player || {fieldlink_tablet_role == "Battlefield Commander"}];
  _payload = [_r select 2,_r select 3,_r select 4,_r select 5,_r select 9,_r select 0,_r select 10,_r param [11,-1],_r param [12,1]];
 };
};
if (_mode == "context" && {_d getVariable ["opsEdit",false]}) then {
 private _index = _d getVariable ["opsMarker",-1];
 if (_index >= 0 && {_index < count (fieldlink_tablet_opsDraft select 2)}) then {_payload = +(fieldlink_tablet_opsDraft select 2 select _index);_payload set [5,_index];_payload set [6,0];};
};
// Double-click an existing private-plan marker to edit it in place.
if (_d getVariable ["opsEdit",false] && {_mode == "new"} && {count _anchor == 2}) then {
 private _m = _d getVariable ["mapControl",controlNull]; private _best = 24*24; private _index = -1;
 {private _screen = _m ctrlMapWorldToScreen (_x select 0);
  if (count _screen == 2) then {private _dx = ((_screen select 0)-(_anchor select 0))/pixelW;private _dy = ((_screen select 1)-(_anchor select 1))/pixelH;
   private _distance = _dx*_dx+_dy*_dy;if (_distance < _best) then {_best = _distance;_index = _forEachIndex;};};
 } forEach (fieldlink_tablet_opsDraft select 2);
 if (_index >= 0) then {_payload = +(fieldlink_tablet_opsDraft select 2 select _index);_payload set [5,_index];_payload set [6,0];};
};
if ((_payload select 0) isEqualTo []) exitWith {["status","Select a shared marker first."] call fieldlink_fnc_tablet_web;};
["cancel"] call fieldlink_fnc_tablet_marker;
_d setVariable ["markerPayload",_payload];

private _map = _d getVariable ["mapControl",controlNull];
if (isNull _map) exitWith {};
(_d getVariable "rect") params ["_left","_top","_w","_h"];
// Freeze the world position at the double-click. Menu movement never retargets it.
if (_anchor isEqualTo []) then {_anchor = _map ctrlMapWorldToScreen (_payload select 0);};
private _bounds = ctrlPosition _map;
_bounds params ["_mapX","_mapY","_mapW","_mapH"];
if (count _anchor != 2) then {_anchor = [_mapX+_mapW/2,_mapY+_mapH/2];};
_d setVariable ["markerAnchor",_anchor];
private _t = date;
_d setVariable ["markerStamp",format ["%1%2:%3%4",["","0"] select ((_t select 3)<10),_t select 3,["","0"] select ((_t select 4)<10),_t select 4]];
["show",if (_mode == "context") then {"context"} else {["main","edit"] select ((_payload select 5) >= 0)}] call FIELDLINK_FUNC(tablet,markerMenu);
