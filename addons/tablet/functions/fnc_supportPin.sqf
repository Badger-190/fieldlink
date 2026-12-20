#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_mode","tick"],["_id",-1]];
private _layer = "fieldlink_tablet_supportPin" call BIS_fnc_rscLayer;
private _valid = !isNull player && {alive player} && {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")} && {fieldlink_tablet_role != ""} && {player == fieldlink_tablet_sessionPlayer} && {side group player == fieldlink_tablet_sessionSide};
private _allowed = {
 params ["_row"];
 [_row,getPlayerUID player,str side group player,fieldlink_tablet_branch,fieldlink_tablet_role,fieldlink_tablet_access select 3] call FIELDLINK_FUNC(tablet,supportPinAllowed)
};
if (_mode in ["pin","computer"]) exitWith {
 private _rows = fieldlink_tablet_supportClient select {(_x select 0) == _id};
 if (!_valid || {_rows isEqualTo []} || {!([_rows select 0] call _allowed)}) exitWith {};
 private _r = _rows select 0;
 if (_mode == "pin") then {fieldlink_tablet_supportPinned = [-1,_id] select (fieldlink_tablet_supportPinned != _id);} else {
  if ((_r select 6) == "Artillery Fire Mission") then {fieldlink_tablet_supportComputer = [-1,_id] select (fieldlink_tablet_supportComputer != _id);};
 };
 ["tick"] call FIELDLINK_FUNC(tablet,supportPin);
 ["support"] call FIELDLINK_FUNC(tablet,web);
};
if (!_valid) then {fieldlink_tablet_supportPinned = -1; fieldlink_tablet_supportComputer = -1;};
private _fresh = diag_tickTime-fieldlink_tablet_supportReceived <= 8;
private _rows = fieldlink_tablet_supportClient select {[_x] call _allowed};
if ((_rows findIf {(_x select 0) == fieldlink_tablet_supportPinned}) < 0) then {fieldlink_tablet_supportPinned = -1;};
if ((_rows findIf {(_x select 0) == fieldlink_tablet_supportComputer}) < 0) then {fieldlink_tablet_supportComputer = -1;};
// Draw on the artillery computer's native map only, never global map markers.
// Resolve its map from the engine config rather than assuming a display ID.
if (_fresh && {_valid} && {fieldlink_tablet_supportComputer >= 0} && {shownArtilleryComputer}) then {
 private _mapId = getNumber (configFile >> "RscDisplayArtillery" >> "controls" >> "Map" >> "idc");
 if (_mapId <= 0) then {_mapId = 500;};
 {
  private _map = _x displayCtrl _mapId;
  if (!isNull _map && {ctrlType _map == 101} && {!(_map getVariable ["fieldlink_supportDraw",false])}) then {
   _map setVariable ["fieldlink_supportDraw",true];
   _map ctrlAddEventHandler ["Draw",{
    params ["_map"];
    if (!shownArtilleryComputer || {!alive player} || {fieldlink_tablet_role == ""} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {diag_tickTime-fieldlink_tablet_supportReceived > 8}) exitWith {};
    private _rows = fieldlink_tablet_supportClient select {(_x select 0) == fieldlink_tablet_supportComputer && {[_x,getPlayerUID player,str side group player,fieldlink_tablet_branch,fieldlink_tablet_role,fieldlink_tablet_access select 3] call FIELDLINK_FUNC(tablet,supportPinAllowed)}};
    if (_rows isEqualTo []) exitWith {};
    private _r = _rows select 0;
    {
     // Fixed screen-sized dot with a dark rim remains visible on light terrain.
     private _icon = "\A3\ui_f\data\Map\Markers\Military\dot_CA.paa";
     _map drawIcon [_icon,[.02,.02,.02,1],_x,40,40,0,"",0];
     private _label = format ["Request #%1",_r select 0];
     if (count (_r select 7) > 1) then {_label = _label + format [" / Target %1",_forEachIndex+1];};
     _map drawIcon [_icon,[1,.85,.2,1],_x,32,32,0,_label,2,.05,"RobotoCondensedBold","right"];
    } forEach (_r select 7);
   }];
  };
 } forEach allDisplays;
};
private _show = _valid && {_fresh} && {fieldlink_tablet_supportPinned >= 0} && {!visibleMap} && {!shownArtilleryComputer} && {isNull (uiNamespace getVariable ["fieldlink_tablet_display",displayNull])};
if (!_show) exitWith {_layer cutText ["","PLAIN"];};
private _r = (_rows select {(_x select 0) == fieldlink_tablet_supportPinned}) select 0;
private _hud = uiNamespace getVariable ["fieldlink_tablet_supportHUD",displayNull];
if (isNull _hud) then {_layer cutRsc ["fieldlink_tablet_supportHUD","PLAIN",0,false]; _hud = uiNamespace getVariable ["fieldlink_tablet_supportHUD",displayNull];};
if (isNull _hud) exitWith {};
private _lines = [format ["#%1 %2 | %3",_r select 0,_r select 6,_r select 9],"From: "+(_r select 3)];
private _labels = if ((_r select 6) == "Transport") then {["Pickup","Drop-off"]} else {if (count (_r select 7) == 3) then {["IP/BP","Target","Egress"]} else {["Target"]}};
{_lines pushBack format ["%1: %2",_labels param [_forEachIndex,"Location"],[_x,10] call FIELDLINK_FUNC(tablet,grid)];} forEach (_r select 7);
private _fields = (_r select 8) select {(_x select 1) != "" && {(_x select 0) != "grid"}};
private _remaining = 11-count _lines;
{_lines pushBack (((_x select 0)+": "+(_x select 1)) select [0,64]);} forEach (_fields select [0,_remaining]);
_lines pushBack "Full details / Unpin: tablet request";
private _control = _hud displayCtrl 1;
_control ctrlSetText ((_lines apply {if (count _x > 48) then {(_x select [0,45])+"..."} else {_x}}) joinString toString [10]);
_control ctrlSetPosition [safeZoneX+safeZoneW*.015,safeZoneY+safeZoneH*.26,safeZoneW*.27,safeZoneH*(.025*count _lines+.015)];
_control ctrlCommit 0;
