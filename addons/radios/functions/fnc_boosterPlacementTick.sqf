#include "\z\fieldlink\addons\main\script_function.hpp"
private _state = missionNamespace getVariable [FIELDLINK_QVAR(radios,placement),[]];
if (_state isEqualTo []) exitWith {};
_state params ["_preview","_unit","_rotation"];
if (isNull _preview || {(_unit isNotEqualTo player)} || {!([_unit] call FIELDLINK_FUNC(radios,boosterAvailable))}) exitWith {["cancel"] call FIELDLINK_FUNC(radios,boosterPlacement);};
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
