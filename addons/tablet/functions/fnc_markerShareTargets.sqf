#include "\z\fieldlink\addons\main\script_function.hpp"
// Authority is derived from authenticated roles and applied fireteam slots.
params ["_unit","_marker","_targets"];
private _uid = getPlayerUID _unit; private _s = fieldlink_tablet_sessions getOrDefault [_uid,[]];
private _role = _s param [2,""];
private _formations = _targets select {(_x select 0) find "formation:" == 0};
private _platoons = _formations select {private _s = fieldlink_tablet_sessions getOrDefault [(_x select 0) select [10],[]]; (_x param [3,""]) == "platoon" || {(_s param [2,""]) in ["Platoon Leader","Squadron Commander"]}};
private _squads = _formations select {private _s = fieldlink_tablet_sessions getOrDefault [(_x select 0) select [10],[]]; (_x param [3,""]) == "squad" || {(_s param [2,""]) in ["Squad Leader","Vehicle Commander","Flight Commander"]}};
if (_role == "Battlefield Commander") exitWith {[_targets select 0]+_platoons+_squads};
if (_role in ["Platoon Leader","Squadron Commander"]) exitWith {[_targets select 0]+_platoons};
private _access = [_unit] call FIELDLINK_FUNC(tablet,access);
if (!(_role in ["Squad Leader","Vehicle Commander","Flight Commander"]) && {!("fireteam" in (_access select 3))}) exitWith {[]};
private _own = _squads select {_uid in (_x select 2) && {(_marker select 6) in (_x select 2)}};
if (_own isEqualTo []) exitWith {[]};
private _parent = _platoons select {_uid in (_x select 2)};
if (_parent isEqualTo []) exitWith {[]};
private _members = _parent select 0 select 2;
private _links = fieldlink_tablet_commandPlatoons getOrDefault [str side group _unit+":"+((_parent select 0 select 0) select [10]),[]];
_parent+(_squads select {((_x select 0) select [10]) in _links || {((_x select 0) select [10]) in _members}})
