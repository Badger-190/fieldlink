#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_viewer"];
private _uid = getPlayerUID _viewer; private _side = side group _viewer;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
private _ctx = [_viewer] call FIELDLINK_FUNC(tablet,airContext);
_ctx params ["_flightKey","_flight","_squadronKey","_squadron"];
private _ids = [[_uid,_session select 2]];
if ((_session select 2) == "Squadron Commander" && {_squadron isNotEqualTo []}) then {
 {private _f = fieldlink_tablet_flights getOrDefault [_x select 0,[]]; if (_f isNotEqualTo [] && {(_f select 0) == _side}) then {_ids pushBackUnique [_x select 0,"Flight Commander"]; {_ids pushBackUnique [_x select 0,"Pilot"];} forEach (_f select 1 select 1);};} forEach (_squadron select 1 select 1);
} else {
 if (_flight isNotEqualTo []) then {_ids pushBackUnique [_flightKey,"Flight Commander"]; {_ids pushBackUnique [_x select 0,"Pilot"];} forEach (_flight select 1 select 1);};
};
private _tracks = []; private _seen = [];
{
 _x params ["_personUID","_expectedRole"];
 private _s = fieldlink_tablet_sessions getOrDefault [_personUID,[]];
 if (count _s >= 4 && {(_s select 1) == _side} && {(_s select 3) == "Air"} && {(_s select 2) == _expectedRole}) then {
  private _p = _s select 0;
  if (!isNull _p && {alive _p} && {side group _p == _side} && {([_p,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {
   private _object = if (objectParent _p isKindOf "Air") then {objectParent _p} else {_p};
   if (!(_object in _seen)) then {
    _seen pushBack _object;
    private _type = fieldlink_tablet_pilotTypes getOrDefault [str _side+":"+_personUID,""];
    _tracks pushBack [_object,(["vehicle","group"] select (_object == _p)),getPosASL _object,getDir _object,groupId group _p+" | "+name _p,(["b_air","b_plane"] select (_type == "Fixed Wing")),"MAIN",1];
   };
  };
 };
} forEach _ids;
_tracks
