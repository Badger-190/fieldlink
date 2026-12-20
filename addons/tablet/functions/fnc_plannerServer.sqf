#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_payload",[],[[]]]];
if (!isServer || {!isRemoteExecuted} || {isNull _unit} || {!isPlayer _unit} || {owner _unit != remoteExecutedOwner}) exitWith {};
private _uid = getPlayerUID _unit;
private _curator = !isNull getAssignedCuratorLogic _unit;
private _session = (missionNamespace getVariable ["fieldlink_tablet_sessions",createHashMap]) getOrDefault [_uid,[]];
private _bfc = count _session >= 3 && {(_session select 0) == _unit} && {(_session select 1) == side group _unit} && {(_session select 2) == "Battlefield Commander"} && {alive _unit} && {([_unit,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")};
private _reply = {params ["_kind","_data"];if (_kind == "error") then {[{format ["Fieldlink Op Board request rejected: action=%1 reason=%2",_action,_data]}] call FIELDLINK_FUNC(main,rptLog);};[_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_plannerResponse",owner _unit];};
if (!_curator && {!_bfc}) exitWith {["error","Only battlefield commanders or Zeus may publish or edit live plans."] call _reply;};
if (isNil "fieldlink_tablet_operations") then {fieldlink_tablet_operations = createHashMap;};
private _canRead = {params ["_r"];_curator || {(_r select 1) == str side group _unit}};
// Give pre-planner operations stable phase IDs without changing their content.
{if (count _y < 10 && {(_y select 5) isNotEqualTo []}) then {_y set [8,worldName];private _id = _x;private _ids = [];{_ids pushBack format ["%1:%2",_id,_forEachIndex];} forEach (_y select 5 select 3);_y set [9,_ids];};} forEach fieldlink_tablet_operations;
if (_action == "list") exitWith {
 private _rows = [];{if ((_y select 5) isNotEqualTo [] && {[_y] call _canRead}) then {_rows pushBack [_x,_y select 5 select 0,_y select 1,_y select 4,_y select 7,(_y select 5 select 3) apply {_x select 0}];};} forEach fieldlink_tablet_operations;
 ["list",_rows] call _reply;
};
if (_action == "get") exitWith {
 if (diag_tickTime-(_unit getVariable ["fieldlink_plannerDownloadAt",-10]) < .5) exitWith {};_unit setVariable ["fieldlink_plannerDownloadAt",diag_tickTime];
 private _id = _payload param [0,"",[""]];private _record = fieldlink_tablet_operations getOrDefault [_id,[]];
 if (_record isEqualTo [] || {!([_record] call _canRead)} || {(_record select 5) isEqualTo []}) exitWith {};
 private _text = str [_id,_record select 4,_record select 1,_record select 7,[1,worldName,_record select 5,_record select 9]];
 private _total = ceil (count _text/6000);private _ticket = format ["%1:%2",diag_tickTime,random 1e6];
 for "_i" from 0 to (_total-1) do {["chunk",[_ticket,_i,_total,_text select [_i*6000,6000]]] call _reply;};
};
if (_action != "upload" || {count _payload != 4}) exitWith {};
_payload params ["_token","_index","_total","_text"];
if !(_token isEqualType "" && {count _token <= 96} && {_index isEqualType 0} && {_total isEqualType 0} && {_index == floor _index} && {_total == floor _total} && {_index >= 0} && {_index < _total} && {_total <= 50} && {_text isEqualType ""} && {count _text <= 6000}) exitWith {};
private _done = _unit getVariable ["fieldlink_plannerLastPublish",[]];
if ((_done param [0,""]) == _token) exitWith {["published",_done select 1] call _reply;};
private _upload = _unit getVariable ["fieldlink_plannerUpload",[]];
if (_index == 0) then {_upload = [_token,_total,[],diag_tickTime];_unit setVariable ["fieldlink_plannerUpload",_upload];};
if (count _upload != 4 || {(_upload select 0) != _token} || {(_upload select 1) != _total} || {diag_tickTime-(_upload select 3) > 30} || {count (_upload select 2) != _index}) exitWith {};
(_upload select 2) pushBack _text;
if (_index+1 != _total) exitWith {};
_unit setVariable ["fieldlink_plannerUpload",[]];
private _data = parseSimpleArray ((_upload select 2) joinString "");
if (count _data != 5) exitWith {};
_data params ["_target","_revision","_side","_file","_replacement"];
if !(_target isEqualType "" && {_revision isEqualType 0} && {_side in ["WEST","EAST","GUER","CIV"]}) exitWith {};
private _record = fieldlink_tablet_operations getOrDefault [_target,[]];
if (_target != "" && {_record isEqualTo [] || {!([_record] call _canRead)} || {(_record select 1) != _side}}) exitWith {["error","Replacement operation is unavailable or belongs to another side. Choose New operation."] call _reply;};
private _decision = [_record,_file,_revision,_replacement,worldName,worldSize] call FIELDLINK_FUNC(tablet,plannerPublish);
if !(_decision select 0) exitWith {["error",_decision select 1] call _reply;};
if (_target == "") then {
 if (count fieldlink_tablet_operations >= 128) exitWith {};
 fieldlink_tablet_planNext = (missionNamespace getVariable ["fieldlink_tablet_planNext",0])+1;
 _target = "planner:"+str fieldlink_tablet_planNext;
 _record = [_target,_side,_uid,name _unit,0,[],["",[],[],[]],0,worldName,[]];
};
if (_record isEqualTo []) exitWith {["error","Mission operation limit reached."] call _reply;};
(_decision select 2) params ["_plan","_ids","_phase"];
_record set [3,name _unit];_record set [4,(_record select 4)+1];_record set [5,_plan];_record set [7,_phase];_record set [8,worldName];_record set [9,_ids];
fieldlink_tablet_operations set [_target,_record];
private _result = [_target,_record select 4,"Operation published.",_token];
_unit setVariable ["fieldlink_plannerLastPublish",[_token,_result]];
[{format ["Fieldlink Op Board published: id=%1 revision=%2 side=%3 phases=%4",_target,_record select 4,_side,count _ids]}] call FIELDLINK_FUNC(main,rptLog);
["published",_result] call _reply;
