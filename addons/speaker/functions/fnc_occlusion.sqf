#include "\z\fieldlink\addons\main\script_function.hpp"
FIELDLINK_EXTENSION callExtension format ["music volume 0 %1",if (missionNamespace getVariable ["fieldlink_speaker_listen",true]) then {missionNamespace getVariable ["fieldlink_speaker_master",1]} else {0}];
private _mutedPlayers = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_speaker_mutedPlayers",[]];
private _gainFor = {
 params ["_speaker"];
 private _source = _speaker getVariable ["fieldlink_speaker_source",objNull];
 private _uid = if (isNull _source) then {_speaker getVariable ["fieldlink_speaker_sourceUid",""]} else {getPlayerUID _source};
 [_speaker getVariable ["fieldlink_speaker_personalVolume",1],_speaker getVariable ["fieldlink_speaker_personalMute",false],_uid,_mutedPlayers] call FIELDLINK_FUNC(speaker,listenGain)
};
// Reapply local preferences before the first received frame after reconnect.
{
 private _id = _x getVariable ["fieldlink_speaker_id",0];
 if (_id > 0 && {(_x getVariable ["fieldlink_speaker_sourceUid",""]) != "" || {!isNull (_x getVariable ["fieldlink_speaker_source",objNull])} || {!(isNil {_x getVariable "fieldlink_speaker_personalVolume"})} || {!(isNil {_x getVariable "fieldlink_speaker_personalMute"})}}) then {
  private _gain = [_x] call _gainFor;
  FIELDLINK_EXTENSION callExtension format ["music volume %1 %2",_id,_gain];
 };
} forEach fieldlink_speaker_objects;
// Prune expired emitter histories so reused transport identities do not inherit old cover.
{if (diag_tickTime-((fieldlink_speaker_paths get _x) select 1)>2) then {fieldlink_speaker_paths deleteAt _x;};} forEach keys fieldlink_speaker_paths;
private _raw = FIELDLINK_EXTENSION callExtension "music_sources";
if ((_raw select [0,1]) != "[") exitWith {};
{
 _x params ["_id","_xPos","_yPos","_zPos","_debug","_emitter",["_listenIndex",0]];
 private _index = fieldlink_speaker_objects findIf {str (_x getVariable ["fieldlink_speaker_id",0]) == _emitter};
 private _source = if (_index < 0) then {objNull} else {fieldlink_speaker_objects select _index};
 private _personal = [_source] call _gainFor;
 FIELDLINK_EXTENSION callExtension format ["music volume %1 %2",_emitter,_personal];
 private _listeners = missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusListeners),[[eyePos player,player]]];
 (_listeners param [_listenIndex,[eyePos player,player]]) params ["_listenPos","_listenerObject"];
 private _probe = [[_xPos,_yPos,_zPos],_listenPos,_source,_listenerObject] call FIELDLINK_FUNC(voice,obstruction);
 [[_xPos,_yPos,_zPos],_source,_emitter,_listenIndex,_probe,true] call FIELDLINK_FUNC(voice,routeHints);
 private _key = _id+":"+_emitter;
 private _body = attachedTo _source; if (isNull _body) then {_body = _source;};
 private _context = [_source,_body,objectParent _body,objectParent _listenerObject,isTurnedOut _listenerObject,_listenIndex];
 private _history = fieldlink_speaker_paths getOrDefault [_key,[[],diag_tickTime,[]]];
 if ((_history param [2,[]]) isNotEqualTo _context) then {_history = [[],diag_tickTime,_context];};
 private _from = [_xPos,_yPos,_zPos];
 private _cached = _history param [3,[]];
 if (count _cached != 4 || {diag_tickTime-(_cached select 1)>0.75} || {_from distance (_cached select 2)>1} || {_listenPos distance (_cached select 3)>1}) then {
  _cached = [[_from,_listenPos,_source,_listenerObject,_probe] call FIELDLINK_FUNC(speaker,outdoorPath),diag_tickTime,_from,_listenPos];
 };
 (_cached select 0) params ["_outdoorProbe","_outdoor","_arrival"];
 private _path = [_outdoorProbe,_history select 0,diag_tickTime-(_history select 1),_outdoor] call FIELDLINK_FUNC(speaker,acousticPath);
 fieldlink_speaker_paths set [_key,[_path,diag_tickTime,_context,_cached]];
 FIELDLINK_EXTENSION callExtension format ["music_occlusion %1 %2 %3 %4 %5 %6 %7 %8",_id,_path select 0,_path select 1,_path select 2,parseNumber _outdoor,_arrival select 0,_arrival select 1,_arrival select 2];
} forEach (parseSimpleArray _raw);
