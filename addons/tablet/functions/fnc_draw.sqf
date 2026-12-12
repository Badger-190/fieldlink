#include "..\script_component.hpp"
disableSerialization;
params ["_m"];
private _d = ctrlParent _m;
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
private _catalog = call fieldlink_fnc_tablet_catalog;
{
 _x params ["_id","_side","_pos","_type","_label","_heading","_uid","_author","_time","_size"];
 private _entry = _catalog select _type;
 private _text = if (_label == "") then {_entry select 0} else {_label};
 if ((_entry select 1) == "b_hq") then {_text = _text+" (map marker)";};
 if (_size > 0) then {_text = _text+" ("+(["","Individual","Team","Squad","Section","Platoon"] select _size)+")";};
 private _color = _entry select 2;
 if (_id == (_d getVariable ["selected",-1])) then {_color = [1,1,.3,1];};
 _m drawIcon [getText (configFile >> "CfgMarkers" >> (_entry select 1) >> "icon"),_color,_pos,24,24,0,["",_text] select _labels,1,.03,"RobotoCondensed"];
 if (_heading >= 0) then {_m drawIcon ["\A3\ui_f\data\map\markers\military\arrow2_CA.paa",_color,_pos,12,12,_heading,"",1,.02,"RobotoCondensed"];};
} forEach (fieldlink_tablet_data select 1);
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
 {[_x select 3,[.85,.75,.35,1]] call _strokeDraw;} forEach fieldlink_tablet_drawingsClient;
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
private _readout = format ["YOU %1 | %2 m ASL%7CURSOR %3 | %4 m ASL%7%5 m | %6 degrees",[getPosATL player] call fieldlink_fnc_tablet_grid,round ((getPosASL player) select 2),[_cursor] call fieldlink_fnc_tablet_grid,round _elev,round _distance,round _bearing,toString [10]];
private _selected = _d getVariable ["selected",-1];
private _i = (fieldlink_tablet_data select 1) findIf {(_x select 0) == _selected};
private _status = ["WAITING FOR BFT DATA","BFT CONNECTED"] select _fresh;
if (_i >= 0) then {private _row = (fieldlink_tablet_data select 1) select _i; _status = format ["%1 | %2",_row select 7,_row select 4];};
// Bound browser traffic to ten updates per second, independent of frame rate.
if (diag_tickTime >= (_d getVariable ["nextWebReadout",0])) then {
 _d setVariable ["nextWebReadout",diag_tickTime+.1];
 ["readout",[_status,_readout]] call fieldlink_fnc_tablet_web;
};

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
