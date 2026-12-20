#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_action",["_cell",-1]];
private _obj = missionNamespace getVariable ["fieldlink_jamming_hackTarget",objNull];
switch (_action) do {
 case "select": {
  _obj = missionNamespace getVariable ["fieldlink_hacking_selected",objNull];
  if (!([player,_obj] call fieldlink_fnc_jamming_hackEligible)) exitWith {};
  fieldlink_jamming_hackTarget = _obj;
  fieldlink_hacking_goal = [player,_obj] call fieldlink_fnc_jamming_hackGoal;
  fieldlink_jamming_hackView = true;fieldlink_jamming_hackBoard = [];fieldlink_jamming_hackResult = "ready";
  fieldlink_jamming_small = false;
  [findDisplay 15550,false,true] call fieldlink_fnc_jamming_detectDraw;
 };
 case "begin": {if (serverTime >= (missionNamespace getVariable ["fieldlink_jamming_retryAt",0])) then {fieldlink_jamming_hackResult = "waiting";["hackBegin",_obj] call fieldlink_fnc_jamming_request;};};
 case "game";
 case "rotate": {
  private _state = missionNamespace getVariable ["fieldlink_jamming_hackBoard",[]];
  if (count _state >= 10 && {serverTime >= (_state select 9)}) then {["hackRotate",_obj,[_state select 1,if (_cell isEqualType []) then {_cell} else {[_cell]}]] call fieldlink_fnc_jamming_request;};
 };
 case "controls": {
  if ((missionNamespace getVariable ["fieldlink_hacking_goal","jammer"]) != "jammer") exitWith {["back"] call fieldlink_fnc_jamming_hackAction;};
  fieldlink_jamming_hackView = false;fieldlink_jamming_visible = false;
  (findDisplay 15550) closeDisplay 2;
  ["open",_obj] call fieldlink_fnc_jamming_request;
 };
 case "back": {
  ["hackCancel",_obj] call fieldlink_fnc_jamming_request;
  fieldlink_jamming_hackView = false;fieldlink_jamming_hackBoard = [];
  [findDisplay 15550,false,true] call fieldlink_fnc_jamming_detectDraw;
 };
};
