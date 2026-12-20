#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_target","_side",["_finder",objNull]];
if (!isServer || {isNull _target} || {!(_side in [west,east,independent,civilian])}) exitWith {false};
private _id = _target getVariable ["fieldlink_hacking_intelId",""];
private _record = (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]) getOrDefault [_id,[]];
if (count _record < 3) exitWith {false};
private _sides = +(_record select 2);
if (_side in _sides) exitWith {true};
_sides pushBack _side;
_record set [2,_sides];
_target setVariable ["fieldlink_hacking_unlocked",_sides,true];
fieldlink_hacking_nextIntelSync = 0;
// Live award only, not periodic snapshots, respawns or JIP history delivery.
["intelFound",[_record select 0]] remoteExecCall ["fieldlink_fnc_jamming_response",allPlayers select {side group _x == _side}];
if (!isNull _finder && {isPlayer _finder} && {side group _finder == _side} && {count _record > 3} && {(_record select 3) isNotEqualTo []}) then {
 [_finder,"intelPlay",objNull,[_id,0]] call fieldlink_fnc_jamming_intelAudioServer;
};
true
