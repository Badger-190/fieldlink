#include "\z\fieldlink\addons\main\script_function.hpp"
// Called after the jamming dispatcher authenticates the requesting player.
params ["_unit","_action","_target","_data"];
private _reply = {params ["_payload"];["intelAudio",_payload] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
if (_action == "intelPlay") exitWith {
 _data params [["_id","",[""]],["_index",0,[0]],["_token",0,[0]]];
 private _record = (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]) getOrDefault [_id,[]];
 if (count _record < 4 || {!(side group _unit in (_record select 2))}) exitWith {};
 private _audio = _record select 3;
 if (_audio isEqualTo []) exitWith {};
 if ((_audio select 0) == "file") exitWith {if (_index == 0) then {[["file",_audio select 1]] call _reply;};};
 private _chunks = _audio select 1;
 if (_index < 0 || {_index != floor _index} || {_index >= count _chunks}) exitWith {};
 if (_index == 0) then {
  _token = (_unit getVariable ["fieldlink_hacking_audioToken",0])+1;
  _unit setVariable ["fieldlink_hacking_audioToken",_token];
 };
 if (_token != (_unit getVariable ["fieldlink_hacking_audioToken",-1])) exitWith {};
 for "_i" from _index to ((_index+3) min (count _chunks-1)) do {
  [["chunk",_id,_i,count _chunks,_chunks select _i,_token]] call _reply;
 };
};
if (isNull getAssignedCuratorLogic _unit) exitWith {};
private _session = _unit getVariable ["fieldlink_hacking_intelSession",[]];
if (count _session != 2 || {_target isNotEqualTo (_session select 0)} || {serverTime > (_session select 1)}) exitWith {};
if (_action == "intelUploadStart") exitWith {
 private _count = _data param [0,0,[0]];
 if (_count < 1 || {_count > 120} || {_count != floor _count}) exitWith {};
 _unit setVariable ["fieldlink_hacking_audioUpload",[_target,_count,[]]];
 [["upload",0,_target]] call _reply;
};
private _upload = _unit getVariable ["fieldlink_hacking_audioUpload",[]];
if (count _upload != 3 || {(_upload select 0) isNotEqualTo _target}) exitWith {};
_data params [["_index",-1,[0]],["_chunk","",[""]]];
private _chunks = _upload select 2;
if (_index != count _chunks || {_index >= (_upload select 1)} || {count _chunk < 2} || {count _chunk > 8000} || {count _chunk mod 2 != 0} || {(toArray _chunk) findIf {!(_x in toArray "0123456789abcdef")} >= 0}) exitWith {};
if (_index < (_upload select 1)-1 && {count _chunk != 8000}) exitWith {};
_chunks pushBack _chunk;
if (count _chunks mod 4 == 0 || {count _chunks == (_upload select 1)}) then {[["upload",count _chunks,_target]] call _reply;};
