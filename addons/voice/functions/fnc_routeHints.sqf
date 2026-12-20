#include "\z\fieldlink\addons\main\script_function.hpp"
// Each hint affects only this authenticated curator's receive path, never transmit range.
params ["_from","_source","_emitter","_index","_probe",["_music",false]];
if (isNull curatorCamera || {isNull getAssignedCuratorLogic player} || {!(_index in [1,2])} || {!((missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusMode),0]) in [2,3])}) exitWith {};
private _listeners = missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusListeners),[]];
if (count _listeners != 3 || {isNull ((_listeners select 2) select 1)}) exitWith {};
private _otherIndex = 3-_index;
(_listeners select _otherIndex) params ["_to","_object"];
private _other = [_from,_to,_source,_object] call FIELDLINK_FUNC(voice,obstruction);
private _paths = if (_index == 1) then {[_probe,_other]} else {[_other,_probe]};
private _command = ["route_hint","music_route_hint"] select _music;
FIELDLINK_EXTENSION callExtension format ["%1 %2 %3 %4 %5 %6 %7",_command,_emitter,(_paths select 0) select 0,(_paths select 0) select 2,(_paths select 1) select 0,(_paths select 1) select 2,_index];
