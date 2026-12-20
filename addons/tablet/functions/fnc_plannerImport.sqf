#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_value"];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (_mode == "listMarkers") exitWith {
 private _selected = if (is3DEN) then {get3DENSelected "marker"} else {[]};
 _d setVariable ["imports",allMapMarkers apply {[_x,markerText _x,markerType _x,markerShape _x,_x in _selected]}];
};
if !(_value isEqualType [] && {count _value <= 200} && {_value isEqualTypeAll ""}) exitWith {};
private _catalog = call FIELDLINK_FUNC(tablet,catalog);private _plan = parseSimpleArray str fieldlink_tablet_opsDraft;
private _copied = 0;private _skipped = 0;
private _palette = ["ColorYellow","ColorRed","ColorBlue","ColorGreen","ColorWhite","ColorOrange","ColorPink","ColorBlack"];
{
 private _name = _x;
 if (_name in allMapMarkers) then {
  private _color = _palette find markerColor _name;private _pos = markerPos _name;private _dir = markerDir _name;
  if (markerShape _name == "ICON") then {
   private _type = _catalog findIf {(_x select 1) == markerType _name};
   if (!isClass (configFile >> "CfgMarkers" >> markerType _name)) then {_skipped = _skipped+1;} else {
    if (_type < 0) then {_type = 21;};
    private _rgba = getArray (configFile >> "CfgMarkerColors" >> markerColor _name >> "color");if (count _rgba != 4 || {!(_rgba isEqualTypeAll 0)}) then {_rgba = [1,1,1,1];};
    private _scale = ((markerSize _name select 0) max .5) min 3;
    private _mark = [[_pos,_type,markerText _name,-1,0,-1,0,_color,_scale,_dir,markerType _name,_rgba],worldSize] call FIELDLINK_FUNC(tablet,markerValidate);
    if (_mark isNotEqualTo [] && {count (_plan select 2) < 96}) then {(_plan select 2) pushBack _mark;_copied = _copied+1;} else {_skipped = _skipped+1;};
   };
  } else {
   private _points = [];
   if (markerShape _name in ["RECTANGLE","ELLIPSE"]) then {
    (markerSize _name) params ["_w","_h"];
    private _corners = if (markerShape _name == "RECTANGLE") then {[[-_w,-_h],[_w,-_h],[_w,_h],[-_w,_h],[-_w,-_h]]} else {private _p = [];for "_i" from 0 to 32 do {_p pushBack [sin (_i*360/32)*_w,cos (_i*360/32)*_h];};_p};
    _points = _corners apply {[(_pos select 0)+(_x select 0)*cos _dir+(_x select 1)*sin _dir,(_pos select 1)-(_x select 0)*sin _dir+(_x select 1)*cos _dir]};
   };
   if (count _points >= 2 && {count (_plan select 1) < 64}) then {(_plan select 1) pushBack ["free",_points,_color max 0];_copied = _copied+1;} else {_skipped = _skipped+1;};
  };
 } else {_skipped = _skipped+1;};
} forEach (_value arrayIntersect _value);
if ([_plan,worldSize] call FIELDLINK_FUNC(tablet,opsValidate)) then {fieldlink_tablet_opsDraft = _plan;_d setVariable ["status",format ["Copied %1 markers. Skipped %2 unsupported or over-limit entries. Area markers become editable outlines; originals are unchanged.",_copied,_skipped]];} else {_d setVariable ["status","Import exceeds plan bounds or size limits. Nothing imported."];};
