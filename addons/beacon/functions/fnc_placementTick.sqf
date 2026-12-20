#include "\z\fieldlink\addons\main\script_function.hpp"
private _state = missionNamespace getVariable [FIELDLINK_QVAR(beacon,placement),[]];
if (_state isEqualTo []) exitWith {};
_state params ["_preview","_unit","_rotation"];
if (isNull _preview || {_unit isNotEqualTo player} || {!([_unit] call fieldlink_fnc_beacon_available)}) exitWith {["cancel"] call fieldlink_fnc_beacon_placement;};
private _source = _state select 5;
if (isNull _source || {!alive _source}) exitWith {["cancel"] call fieldlink_fnc_beacon_placement;};
if (diag_tickTime >= (_state select 8)) then {_state set [8,diag_tickTime+1];["heartbeat",_source,[],0,_state select 6] call fieldlink_fnc_beacon_request;};
private _position = (eyePos _unit) vectorAdd ((getCameraViewDirection _unit) vectorMultiply 2.5);
private _surface = [_unit,_position,_preview] call FIELDLINK_FUNC(radios,boosterSurface);
private _valid = _surface isNotEqualTo [];
_state set [3,_surface];
private _heading = getDir _unit + _rotation;
_state set [4,_heading];
private _ground = if (_valid) then {_surface select 0} else {_position};
[_preview,if (_valid) then {_surface select 0} else {_ground},if (_valid) then {_surface select 1} else {[0,0,1]},_heading] call FIELDLINK_FUNC(radios,boosterSnap);
_preview hideObject false;
drawIcon3D ["",[[1,0.25,0.15,1],[0.3,1,0.3,1]] select _valid,ASLToAGL (_ground vectorAdd [0,0,1]),0,0,0,[format ["BLOCKED: %1",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementReason),"Move to clear ground"]],"READY: confirm placement"] select _valid,2,0.035,"RobotoCondensedBold"];
