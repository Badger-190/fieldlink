#include "\z\fieldlink\addons\main\script_function.hpp"
// The dispatcher has already authenticated player ownership.
params ["_unit","_action","_obj","_data"];
private _deny = {
 if (_action == "hackBegin") then {["hackEnd",[false,0,_obj,"","cancel"]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
};
private _state = _unit getVariable ["fieldlink_jamming_hack",[]];
if (_action == "hackCancel") exitWith {
 if (count _state >= 9 && {(_state select 0) isEqualTo _obj}) then {[_unit,"cancel","closed"] call fieldlink_fnc_jamming_hackFinish;};
};
if (isNull _obj || {!alive _obj && {(_obj getVariable ["fieldlink_hacking_kind",""]) != "tower"}} || {!([_unit,_obj,5] call fieldlink_fnc_jamming_near)} || {!isNull objectParent _unit} || {([_unit,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {isObjectHidden _obj}) exitWith {call _deny;};
private _registered = ((missionNamespace getVariable ["fieldlink_jamming_registry",createHashMap]) getOrDefault [_obj getVariable ["fieldlink_jamming_id",-1],objNull]) isEqualTo _obj;
if (!_registered && {!(_obj in (missionNamespace getVariable ["fieldlink_hacking_targets",[]]))}) exitWith {call _deny;};
private _goal = [_unit,_obj] call fieldlink_fnc_jamming_hackGoal;
if (!([_unit,_obj] call fieldlink_fnc_jamming_hackEligible)) exitWith {call _deny;};
if (_action == "hackBegin") exitWith {
 if (count _state > 0 || {serverTime < (_unit getVariable ["fieldlink_jamming_retryAt",0])}) exitWith {};
 private _enabled = ["circuit","tune","sequence","packet","timing"] select {missionNamespace getVariable ["fieldlink_hacking_enable_"+_x,true]};
 if (_enabled isEqualTo []) exitWith {["notice","All hacking minigames are disabled by the server."] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];["hackEnd",[false,0,_obj,_goal,"cancel"]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
 private _type = selectRandom _enabled;
 private _token = (_unit getVariable ["fieldlink_jamming_token",0])+1;_unit setVariable ["fieldlink_jamming_token",_token];
 private _duration = missionNamespace getVariable ["fieldlink_jamming_hackTime",15];
 private _startsAt = serverTime+3;
 _state = [_obj,_token,_startsAt+_duration,[_type,_startsAt] call fieldlink_fnc_jamming_gameCreate,_type,_goal,side group _unit,_obj getVariable ["fieldlink_hacking_revision",0],_duration,_startsAt];
 _unit setVariable ["fieldlink_jamming_hack",_state];
 ["hackBoard",_state] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
};
if (count _state < 9 || {count _data != 2} || {_obj isNotEqualTo (_state select 0)} || {(_data select 0) isNotEqualTo (_state select 1)}) exitWith {};
if (serverTime < (_state select 9)) exitWith {};
private _input = _data select 1;
if (!(_input isEqualType []) || {count _input > 2} || {_input findIf {!(_x isEqualType 0) || {!finite _x}} >= 0}) exitWith {};
if (serverTime >= (_state select 2)) exitWith {[_unit,"failure","timeout"] call fieldlink_fnc_jamming_hackFinish;};
if (_goal != (_state select 5) || {side group _unit != (_state select 6)} || {(_obj getVariable ["fieldlink_hacking_revision",0]) != (_state select 7)}) exitWith {[_unit,"cancel","targetChanged"] call fieldlink_fnc_jamming_hackFinish;};
if (diag_tickTime-(_unit getVariable ["fieldlink_hacking_lastInput",-1]) < 0.04) exitWith {};
_unit setVariable ["fieldlink_hacking_lastInput",diag_tickTime];
private _step = [_state select 4,_state select 3,_input,serverTime] call fieldlink_fnc_jamming_gameStep;
_state set [3,_step select 1];
switch (_step select 0) do {
 case 1: {[_unit,"success"] call fieldlink_fnc_jamming_hackFinish;};
 case -1: {[_unit,"failure","mistake"] call fieldlink_fnc_jamming_hackFinish;};
 default {["hackBoard",_state] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
};
