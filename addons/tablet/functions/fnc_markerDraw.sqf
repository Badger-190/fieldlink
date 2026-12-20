#include "\z\fieldlink\addons\main\script_function.hpp"
// Layered symbol, formation overlay and movement arrow follow cTab (Gundy/Riouken).
params ["_map","_mark",["_labels",true],["_selected",false],["_planning",false]];
_mark params ["_pos","_type","_label","_heading","_size"];
private _entry = (call FIELDLINK_FUNC(tablet,catalog)) select _type;
private _colors = [[1,.8,.2,1],[1,.2,.2,1],[.2,.55,1,1],[.2,.9,.35,1],[1,1,1,1],[1,.5,.1,1],[.8,.4,1,1],[.05,.05,.05,1]];
private _c = _mark param [7,-1]; private _color = if (_c < 0) then {_entry select 2} else {_colors select _c};
if (_planning && {count _mark > 10} && {_c < 0}) then {_color = _mark param [11,_color];};
if (_selected) then {_color = [1,1,.3,1];};
private _pixels = 28*(_mark param [8,1])*(_entry param [3,1]); private _icon = _entry select 1;
private _rotation = (if (_type in [24,25]) then {_heading max 0} else {0}) + (if (_planning) then {_mark param [9,0]} else {0});
if (_planning && {count _mark > 10}) then {_icon = _mark select 10;};
private _texture = _icon;
if ((_texture select [0,1]) != "\") then {_texture = getText (configFile >> "CfgMarkers" >> _texture >> "icon");};
private _align = ["right","left"] select (_heading > 0 && {_heading < 180} && {_type < 14 || {_type in [52,53]}});
_map drawIcon [_texture,_color,_pos,_pixels,_pixels,_rotation,["",_label] select _labels,2,.05,"RobotoCondensed",_align];
if (_size > 1 && {_size < 7} && {_type < 14 || {_type in [52,53]}}) then {
 private _overlay = format ["\A3\ui_f\data\map\markers\nato\group_%1.paa",_size-2];
 private _screen = _map ctrlMapWorldToScreen _pos;
 if (count _screen == 2) then {
  private _above = _map ctrlMapScreenToWorld [_screen select 0,(_screen select 1)-pixelH*(_pixels*.55+3)];
  _map drawIcon [_overlay,_color,_above,_pixels,_pixels,0,"",2,.05,"RobotoCondensed"];
 };
};
if (_heading >= 0 && {_type < 14 || {_type in [52,53]}}) then {
 // Use screen pixels so the direction remains legible at every map zoom.
 private _screen = _map ctrlMapWorldToScreen _pos;
 if (count _screen == 2) then {
  private _tip = _map ctrlMapScreenToWorld [(_screen select 0)+sin _heading*pixelW*(_pixels+10),(_screen select 1)-cos _heading*pixelH*(_pixels+10)];
  _map drawArrow [_pos,_tip,_color];
 };
};
