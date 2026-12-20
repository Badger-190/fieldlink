#include "\z\fieldlink\addons\main\script_function.hpp"
// Local map editing. Shared changes still pass through server author/revision checks.
disableSerialization;
params ["_mode",["_v",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {(_d getVariable ["page",""]) != "bft"}) exitWith {false};
private _planning = _d getVariable ["opsEdit",false];
if (_mode == "tool") exitWith {["cancel"] call FIELDLINK_FUNC(tablet,marker);_d setVariable ["markerTool",_v]; true};
if (_mode == "color") exitWith {
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);
 private _i = _d getVariable ["opsMarker",-1];
 if (_planning && {fieldlink_tablet_role == "Battlefield Commander" || {_d getVariable ["planner",false]}} && {_i >= 0 && {_i < count (fieldlink_tablet_opsDraft select 2)}} && {_v in [-1,0,1,2,3,4,5,6,7]}) then {
  private _p = +(fieldlink_tablet_opsDraft select 2 select _i);_p set [5,_i];_p set [6,0];_p set [7,_v];_p set [8,_p param [8,1]];
  ["marker",_p] call FIELDLINK_FUNC(tablet,opsLocal);["state"] call FIELDLINK_FUNC(tablet,opsLocal);
 };true
};
if (_mode == "down") exitWith {
 if (_d getVariable ["opsSelect",false] || {_d getVariable ["supportPicking",false]} || {(_d getVariable ["drawTool","pan"]) != "pan"}) exitWith {false};
 _v params ["_map","_mx","_my",["_shift",false],["_ctrl",false],["_alt",false]];
 private _shared = _d getVariable ["visibleMarkers",[]];
 private _records = if (_planning) then {fieldlink_tablet_opsDraft select 2} else {_shared apply {[_x select 2,_x select 3,_x select 4,_x select 5,_x select 9,_x select 0,_x select 10,_x param [11,-1],_x param [12,1]]}};
 private _index = -1;private _best = 24*24;
 {private _s = _map ctrlMapWorldToScreen (_x select 0);if (count _s == 2) then {private _dx = ((_s select 0)-_mx)/pixelW;private _dy = ((_s select 1)-_my)/pixelH;private _dist = _dx*_dx+_dy*_dy;if (_dist < _best) then {_best = _dist;_index = _forEachIndex;};};} forEach _records;
 if (_planning) then {_d setVariable ["opsMarker",_index];["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
 if (_index < 0) exitWith {false};
 private _p = +(_records select _index);
 private _tool = _d getVariable ["markerKeyMode",_d getVariable ["markerTool","select"]];
 // Recover modifier-only bindings even when the modifier was held before map focus.
 {
  _x params ["_bind","_key","_held","_mode"];
  private _entry = [FIELDLINK_NAME,_bind] call CBA_fnc_getKeybind;
  private _mods = [_shift,_ctrl,_alt];
  if (_held && {!isNil "_entry"} && {[_key,_mods,_entry select 8] call FIELDLINK_FUNC(tablet,markerKeyMatch)}) then {_tool = _mode;};
 } forEach [["markerRotate",FIELDLINK_KEY_LCTRL,_ctrl,"rotate"],["markerResize",FIELDLINK_KEY_LALT,_alt,"resize"]];
 if (!_planning && {(_p select 1) in [24,25]} && {_tool == "rotate"}) then {_d setVariable ["selected",_p select 5];};
 if (!_planning) then {
  private _record = _shared select _index;
  if ((_record select 6) != getPlayerUID player && {fieldlink_tablet_role != "Battlefield Commander"}) then {_tool = "select";};
  _d setVariable ["selected",_p select 5];
  if (!((_p select 1) in [24,25]) || {_tool != "rotate"}) then {_tool = "select";};
 };
 if (_index < 0) exitWith {false};
 if (_planning && {fieldlink_tablet_role != "Battlefield Commander"} && {!(_d getVariable ["planner",false])}) exitWith {false};
 _d setVariable ["markerDrag",[_index,_p,_tool,[_mx,_my],_planning,false]];
 true
};
private _drag = _d getVariable ["markerDrag",[]];
if (_drag isEqualTo []) exitWith {false};
_drag params ["_index","_original","_tool","_start","_wasPlanning","_changed"];
if (_planning != _wasPlanning) exitWith {_d setVariable ["markerDrag",[]];false};
if (_mode == "move") exitWith {
 _v params ["_map","_mx","_my"];
 private _dx = (_mx-(_start select 0))/pixelW;private _dy = (_my-(_start select 1))/pixelH;
 if (!_changed && {_dx*_dx+_dy*_dy < 16}) exitWith {true};
 if (_tool == "select") exitWith {_drag set [5,true];true};
 private _p = [_original,_tool,_dx,_map ctrlMapScreenToWorld _start,_map ctrlMapScreenToWorld [_mx,_my],_planning] call FIELDLINK_FUNC(tablet,markerEdit);
 _d setVariable ["markerDragPreview",_p];_drag set [5,true];
 if (_planning) then {(fieldlink_tablet_opsDraft select 2) set [_index,_p];};true
};
if (_mode == "up") exitWith {
 if (_changed && {_tool != "select"}) then {
  private _p = _d getVariable ["markerDragPreview",_original];
  if (_planning) then {
   private _valid = [_p,worldSize] call FIELDLINK_FUNC(tablet,markerValidate);
   (fieldlink_tablet_opsDraft select 2) set [_index,[_valid,_original] select (_valid isEqualTo [])];
  } else {["edit",_p] call FIELDLINK_FUNC(tablet,request);};
 };
 _d setVariable ["markerDrag",[]];_d setVariable ["markerDragPreview",[]];
 _d setVariable ["markerTool","select"];
 if (_tool == "select" && {!_changed} && {count _v == 3}) then {["context",[],[_v select 1,_v select 2]] call FIELDLINK_FUNC(tablet,marker);};
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);true
};
false
