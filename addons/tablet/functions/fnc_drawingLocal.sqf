#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_value",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {!(_d getVariable ["planner",false]) && {!("bft" in (fieldlink_tablet_access select 3))}}) exitWith {};
if (_mode == "tool") exitWith {
 if (!(_value in ["pan","free","line"])) exitWith {};
 if (!(fieldlink_tablet_role in ["Battlefield Commander","Platoon Leader"])) then {_d setVariable ["drawScope","squad"];};
 _d setVariable ["drawTool",_value]; _d setVariable ["drawStroke",[]]; ["drawingState"] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "color") exitWith {
 if (_value isEqualType 0 && {_value in [0,1,2,3,4,5,6,7]}) then {uiNamespace setVariable ["fieldlink_tablet_drawColor",_value]; ["drawingState"] call FIELDLINK_FUNC(tablet,web);};
};
if (_mode == "scope") exitWith {if (_value in ["squad","side"]) then {_d setVariable ["drawScope",_value];};};
if (_mode == "finish") exitWith {_d setVariable ["drawOrder",false]; _d setVariable ["drawTool","pan"]; ["page","orders"] call FIELDLINK_FUNC(tablet,ui);};
if (_mode == "undo" && {_d getVariable ["opsEdit",false]}) exitWith {["undo"] call FIELDLINK_FUNC(tablet,opsLocal);};
if (_mode == "undo") exitWith {
 if (_d getVariable ["drawOrder",false]) then {private _r = _d getVariable ["orderDrawings",[]]; if (count _r > 0) then {_r deleteAt (count _r-1);};} else {
  private _mine = (fieldlink_tablet_drawingsClient select {(_x select 1) == getPlayerUID player}) apply {_x select 0}; _mine sort true;
  if (_mine isNotEqualTo []) then {["drawingUndo",[_mine param [count _mine-1]]] call FIELDLINK_FUNC(tablet,request);};
 };
 [] spawn {uiSleep .3; ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},fieldlink_tablet_debrief]] call FIELDLINK_FUNC(tablet,request);};
};
// Events pass a map control plus normalized screen coordinates.
_value params ["_m","_x","_y"];
private _p = (_m ctrlMapScreenToWorld [_x,_y]) apply {round (_x*10)/10};
private _tool = _d getVariable ["drawTool","pan"];
if (_tool == "pan") exitWith {};
private _stroke = _d getVariable ["drawStroke",[]];
if (_mode == "down") exitWith {_d setVariable ["drawStroke",[_tool,[_p,_p],uiNamespace getVariable ["fieldlink_tablet_drawColor",0]]];};
if (count _stroke < 2) exitWith {};
private _points = _stroke select 1;
if (_tool == "line") then {_points set [1,_p];} else {
 if ((_points param [count _points-1]) distance2D _p > (ctrlMapScale _m*25 max 1)) then {
  _points = [_points,_p] call FIELDLINK_FUNC(tablet,drawingAppend); _stroke set [1,_points];
 };
};
if (_mode == "up") then {
 _d setVariable ["drawStroke",[]];
 if (!([_stroke,worldSize] call FIELDLINK_FUNC(tablet,drawingValidate))) exitWith {};
 if ((_points select 0) distance2D (_points param [count _points-1]) < 0.1 && {count _points == 2}) exitWith {};
 if (_d getVariable ["opsEdit",false]) exitWith {["stroke",_stroke] call FIELDLINK_FUNC(tablet,opsLocal);};
 if (_d getVariable ["drawOrder",false]) then {
  private _routes = _d getVariable ["orderDrawings",[]];
  if (count _routes >= 16) exitWith {["status","An order can contain up to 16 strokes."] call FIELDLINK_FUNC(tablet,web);};
  _routes pushBack _stroke; _d setVariable ["orderDrawings",_routes];
 } else {
  ["drawingAdd",[_d getVariable ["drawScope","squad"],_stroke,format ["%1:%2:%3",clientOwner,diag_tickTime,random 1e6]]] call FIELDLINK_FUNC(tablet,request);
  [] spawn {uiSleep .3; ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0},fieldlink_tablet_debrief]] call FIELDLINK_FUNC(tablet,request);};
 };
};
