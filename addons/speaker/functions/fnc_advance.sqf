#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object",["_step",1],["_automatic",false]];
private _tracks = _object getVariable ["fieldlink_speaker_tracks",[]];
if (_tracks isEqualTo []) exitWith {};
private _order = _object getVariable ["fieldlink_speaker_order",[]];
if (count _order != count _tracks) then {_order = [];{_order pushBack _forEachIndex;} forEach _tracks;};
private _current = _object getVariable ["fieldlink_speaker_track",0];
private _cursor = (_order find _current) max 0;
private _next = _cursor+_step;
if (_next >= count _order && {_automatic} && {!(_object getVariable ["fieldlink_speaker_loop",false])}) exitWith {_object setVariable ["fieldlink_speaker_playing",false,true];_object setVariable ["fieldlink_speaker_finished",true,true];};
_next = (_next+count _order) mod count _order;
_object setVariable ["fieldlink_speaker_track",_order select _next,true];
_object setVariable ["fieldlink_speaker_epoch",(_object getVariable ["fieldlink_speaker_epoch",0])+1,true];
_object setVariable ["fieldlink_speaker_finished",false,true];
_object setVariable ["fieldlink_speaker_elapsed",0,true];

_object setVariable ["fieldlink_speaker_seekSerial",0,true];_object setVariable ["fieldlink_speaker_duration",0,true];
