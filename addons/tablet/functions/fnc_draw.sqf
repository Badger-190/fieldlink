#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_m"];
private _d = ctrlParent _m;
if (_m != (_d getVariable ["mapControl",controlNull])) exitWith {};
private _r = ctrlPosition _m;
if (diag_frameNo > (_m getVariable ["ready",1e12])) then {
 private _centre = _m ctrlMapScreenToWorld [(_r select 0)+(_r select 2)/2,(_r select 1)+(_r select 3)/2];
 _m setVariable ["lastGoodView",[worldName,ctrlMapScale _m,_centre]];
};
private _fresh = diag_tickTime-fieldlink_tablet_received < 8;
private _tracks = if (_fresh) then {fieldlink_tablet_data select 0} else {[]};
private _labels = fieldlink_tablet_prefs select 1;
private _vehicleObjects = (_tracks select {(_x select 1) == "vehicle"}) apply {_x select 0};
{
 _x params ["_object","_kind","_pos","_dir","_name","_icon","_team","_count"];
 private _show = fieldlink_tablet_prefs select ((["member","group","vehicle"] find _kind) + 2);
 if (_kind in ["engineer","supportTrack","attachment"]) then {_show = true;};
 if (_kind == "group" && {fieldlink_tablet_allUnitsState select 1}) then {_show = true;};
 if (_show && {!isNull _object} && {alive _object}) then {
  // Live interpolation only for tracks authorized in the latest server snapshot.
  _pos = getPosASL _object; _dir = getDir _object;
  if (_kind != "vehicle" && {!isNull objectParent _object} && {vehicle _object in _vehicleObjects} && {fieldlink_tablet_prefs select 4}) then {_show = false;};
  if (_show) then {
   private _color = [.25,.65,1,1];
   if (_kind == "member") then {
    _color = switch (_team) do {case "RED": {[1,.3,.3,1]}; case "GREEN": {[.3,1,.4,1]}; case "BLUE": {[.3,.55,1,1]}; case "YELLOW": {[1,.9,.3,1]}; default {[.75,.95,1,1]};};
   };
   if (_kind == "engineer") then {_color = [1,.8,.2,1];};
   private _texture = getText (configFile >> "CfgMarkers" >> _icon >> "icon"); if (_texture == "") then {_texture = getText (configFile >> "CfgMarkers" >> "mil_dot" >> "icon");};
   _m drawIcon [_texture,_color,_pos,22,22,0,["",_name] select _labels,1,.030,"RobotoCondensed"];
   if (_kind == "group") then {
    private _sizeLevel = 0;
    if (_count > 3) then {_sizeLevel = 1;}; if (_count > 9) then {_sizeLevel = 2;};
    private _sizeIcon = "\A3\ui_f\data\map\markers\nato\group_"+str _sizeLevel+".paa";
    _m drawIcon [_sizeIcon,_color,_pos,22,22,0,"",1,.025,"RobotoCondensed"];
   };
  };
 };
} forEach _tracks;
private _phaseAreas = []; private _activeArea = [];
private _selection = fieldlink_tablet_opsSelection;
private _cached = fieldlink_tablet_opsCache getOrDefault [_selection select 0,[]];
if (!fieldlink_tablet_debrief && {!(_d getVariable ["opsEdit",false])} && {(_selection select 1) != "all"} && {_cached isNotEqualTo []}) then {
 _phaseAreas = (_cached select 1 select 3) apply {_x select 2}; private _index = _selection select 2;
 if ((_selection select 1) == "command" && {count fieldlink_tablet_opsState >= 4}) then {
  private _entry = (fieldlink_tablet_opsState select 3) select {(_x select 0) == (_selection select 0)};
  if (_entry isNotEqualTo []) then {_index = _entry select 0 select 4;};
 };
 _activeArea = _phaseAreas param [_index,[]];
};
private _phaseVisible = {
 params ["_pos"];
 _phaseAreas isEqualTo [] || {(["inside",_activeArea,_pos] call FIELDLINK_FUNC(tablet,opsArea))} || {(_phaseAreas findIf {["inside",_x,_pos] call FIELDLINK_FUNC(tablet,opsArea)}) < 0}
};
private _visibleMarkers = (fieldlink_tablet_data select 1) select {[_x select 2] call _phaseVisible};
_d setVariable ["visibleMarkers",_visibleMarkers];
{
 _x params ["_id","_side","_pos","_type","_label","_heading","_uid","_author","_time","_size"];
 private _mark = [_pos,_type,_label,_heading,_size,_id,_x param [10,0],_x param [11,-1],_x param [12,1]];
 private _preview = _d getVariable ["markerDragPreview",[]];if (_preview isNotEqualTo [] && {!(_d getVariable ["opsEdit",false])} && {(_preview select 5) == _id}) then {_mark = _preview;};
 [_m,_mark,_labels,_id == (_d getVariable ["selected",-1])] call FIELDLINK_FUNC(tablet,markerDraw);
} forEach _visibleMarkers;
_m drawIcon ["\A3\ui_f\data\map\markers\military\arrow2_CA.paa",[1,1,1,1],getPosASL player,20,20,getDir player,"YOU",1,.03,"RobotoCondensed"];
if ((fieldlink_tablet_access select 2) in ["Battlefield Commander","Platoon Leader"]) then {
 {
  _x params ["_pos","_group","_time"];
  if (serverTime-_time < 60) then {_m drawIcon [getText (configFile >> "CfgMarkers" >> "mil_warning" >> "icon"),[1,.4,.1,1],_pos,26,26,0,"IN CONTACT: "+_group,1,.03,"RobotoCondensed"];};
 } forEach (fieldlink_tablet_data param [2,[]]);
};
private _mailPosition = _d getVariable ["mailPosition",[]];
if (count _mailPosition == 3) then {
 _m drawIcon [getText (configFile >> "CfgMarkers" >> "mil_dot" >> "icon"),[1,.85,.25,1],_mailPosition,24,24,0,"MESSAGE POSITION",1,.03,"RobotoCondensed"];
};
private _medicalPosition = _d getVariable ["medicalPosition",[]];
if (count _medicalPosition == 2) then {_m drawIcon [getText (configFile >> "CfgMarkers" >> "mil_warning" >> "icon"),[1,.35,.25,1],_medicalPosition select 0,26,26,0,_medicalPosition select 1,1,.03,"RobotoCondensed"];};
// Skip strokes entirely outside the current map viewport.
private _drawingColors = [[1,.8,.2,1],[1,.2,.2,1],[.2,.55,1,1],[.2,.9,.35,1],[1,1,1,1],[1,.5,.1,1],[.8,.4,1,1],[.05,.05,.05,1]];
private _strokeDraw = {
 params ["_stroke","_color"];
 if (count _stroke > 2) then {_color = _drawingColors select (_stroke select 2);};
 private _pts = _stroke select 1;
 private _rect = ctrlPosition _m;
 private _a = _m ctrlMapScreenToWorld [_rect select 0,_rect select 1];
 private _z = _m ctrlMapScreenToWorld [(_rect select 0)+(_rect select 2),(_rect select 1)+(_rect select 3)];
 private _xs = _pts apply {_x select 0}; private _ys = _pts apply {_x select 1};
 if (selectMax _xs < ((_a select 0) min (_z select 0)) || {selectMin _xs > ((_a select 0) max (_z select 0))} || {selectMax _ys < ((_a select 1) min (_z select 1))} || {selectMin _ys > ((_a select 1) max (_z select 1))}) exitWith {};
 for "_i" from 1 to (count _pts-1) do {_m drawLine [_pts select (_i-1),_pts select _i,_color,5];};
};
if (diag_tickTime-(missionNamespace getVariable ["fieldlink_tablet_drawingReceived",-100]) < 8 && {(missionNamespace getVariable ["fieldlink_tablet_drawingGroup",grpNull]) == group player} && {fieldlink_tablet_orderSide == str side group player}) then {
 private _key = str [fieldlink_tablet_drawingsClient apply {_x select 0},_phaseAreas,_activeArea];
 if (_key != (_m getVariable ["phaseLiveKey",""])) then {
  private _visible = [];
  {
   private _stroke = _x select 3;
   if (_phaseAreas isEqualTo []) then {_visible pushBack _stroke;} else {
    private _outside = [_stroke];
    {private _area = _x; private _next = [];{_next append ([_x,_area,true] call FIELDLINK_FUNC(tablet,opsClip));} forEach _outside;_outside = _next;} forEach _phaseAreas;
    _visible append _outside;
    if (_activeArea isNotEqualTo []) then {_visible append ([_stroke,_activeArea] call FIELDLINK_FUNC(tablet,opsClip));};
   };
  } forEach fieldlink_tablet_drawingsClient;
  _m setVariable ["phaseLiveKey",_key]; _m setVariable ["phaseLiveDrawings",_visible];
 };
 {[_x,[.85,.75,.35,1]] call _strokeDraw;} forEach (_m getVariable ["phaseLiveDrawings",[]]);
};
if (_d getVariable ["drawOrder",false]) then {{[_x,[.5,1,.55,1]] call _strokeDraw;} forEach (_d getVariable ["orderDrawings",[]]);};
private _stroke = _d getVariable ["drawStroke",[]]; if (count _stroke >= 2) then {[_stroke,[1,1,1,1]] call _strokeDraw;};
if (diag_tickTime-fieldlink_tablet_orderReceived < 8) then {
 private _uid = getPlayerUID player;
 {
  _x params ["_id","_author","_name","_type","_pos","_text","_time","_recipients","_target","_cancelled"];
  private _history = fieldlink_tablet_debrief || {_id in fieldlink_tablet_replay};
  if ([_x,_uid,fieldlink_tablet_debrief,fieldlink_tablet_replay] call FIELDLINK_FUNC(tablet,orderMapVisible)) then {
   private _color = [[.45,.85,1,1],[1,.75,.35,1]] select _history;
   _m drawIcon [getText (configFile >> "CfgMarkers" >> "mil_dot" >> "icon"),_color,_pos,25,25,0,format ["%1ORDER %2: %3 | %4",["","REPLAY "] select _history,_id,toUpper _type,_target],1,.03,"RobotoCondensed"];
   {[_x,_color] call _strokeDraw;} forEach (_x param [11,[]]);
  };
 } forEach fieldlink_tablet_ordersClient;
};
[_m] call FIELDLINK_FUNC(tablet,opsDraw);
private _cursor = _m getVariable ["cursor",getPosATL player];
_m drawArrow [getPosASL player,_cursor,[.95,.85,.3,.65]];
private _distance = player distance2D _cursor; private _bearing = player getDir _cursor;
private _elev = getTerrainHeightASL _cursor;
private _readout = [
 format ["YOU %1 | %2 m ASL",[getPosATL player] call fieldlink_fnc_tablet_grid,round ((getPosASL player) select 2)],
 format ["CURSOR %1 | %2 m ASL",[_cursor] call fieldlink_fnc_tablet_grid,round _elev],
 format ["%1 m | %2%3",round _distance,round _bearing,toString [176]]
];
if (_d getVariable ["supportPicking",false]) then {
 private _draft = _d getVariable ["supportDraft",[]];
 if (_draft isNotEqualTo []) then {private _labels = _d getVariable ["supportPointLabels",[]];
  {if (count _x == 3) then {_m drawIcon ["\A3\ui_f\data\Map\Markers\Military\dot_CA.paa",[1,.85,.3,1],_x,24,24,0,_labels param [_forEachIndex,"Location"],1,.045,"RobotoCondensed"];};} forEach (_draft select 2);
 };
};
if (diag_tickTime-fieldlink_tablet_supportReceived < 8) then {
 {private _r = _x; if (!((_r select 9) in ["Completed","Cancelled","Unable"]) && {(_r select 1) == str side group player}) then {
  {_m drawIcon ["\A3\ui_f\data\Map\Markers\Military\dot_CA.paa",[.5,.85,1,1],_x,18,18,0,format ["Support #%1 / %2",_r select 0,_forEachIndex+1],1,.035,"RobotoCondensed"];} forEach (_r select 7);
 };} forEach fieldlink_tablet_supportClient;
};

// Native screen-space controls do not inherit map zoom or drawIcon text scaling.
private _panel = _d displayCtrl 17870;
if (!isNull _panel) then {
 private _boxW = ((_r select 2)*0.40) min (360*pixelW);
 private _boxH = 78*pixelH;
 private _left = (_r select 0)+(_r select 2)-_boxW-pixelW;
 private _top = (_r select 1)+(_r select 3)-_boxH-pixelH;
 _panel ctrlSetPosition [_left,_top,_boxW,_boxH]; _panel ctrlCommit 0;
 {
  private _text = _d displayCtrl (17871+_forEachIndex);
  _text ctrlSetPosition [_left+5*pixelW,_top+(2+25*_forEachIndex)*pixelH,_boxW-10*pixelW,25*pixelH];
  _text ctrlSetFontHeight (20*pixelH);
  _text ctrlSetText _x; _text ctrlCommit 0;
 } forEach _readout;
};
