#include "\z\fieldlink\addons\main\script_function.hpp"
// Permissive surface placement: the preview lets the player judge physical fit.
// Positions are ASL throughout, including raised floors and bridges over water.
params ["_unit","_position",["_ignore",objNull]];
FIELDLINK_VAR(radios,placementReason) = "";
private _reject = {params ["_reason"];FIELDLINK_VAR(radios,placementReason) = _reason;[]};
if (count _position != 3 || {!(_position isEqualTypeAll 0)} || {(_position findIf {!finite _x}) >= 0}) exitWith {["Invalid position"] call _reject};
if ((getPosASL _unit) vectorDistance _position > 5) exitWith {["Too far away"] call _reject};
private _top = _position vectorAdd [0,0,0.4];
private _bottom = _position vectorAdd [0,0,-4];
private _hits = lineIntersectsSurfaces [_top,_bottom,_unit,_ignore,true,1,"GEOM","ROADWAY"];
private _ground = [];
private _up = [0,0,1];
if (_hits isNotEqualTo []) then {
    private _hit = _hits select 0;
    _ground = _hit select 0;
    _up = _hit select 1;
} else {
    // Terrain need not appear as an object intersection. Do not snap through
    // arbitrary heights, or treat open water as a supporting deck.
    private _height = getTerrainHeightASL _position;
    if (!surfaceIsWater _position && {_height <= (_top select 2)} && {_height >= (_bottom select 2)}) then {
        _ground = [_position select 0,_position select 1,_height];
        _up = surfaceNormal _position;
    };
};
if (_ground isEqualTo []) exitWith {["No surface nearby: aim at a floor, deck or ground"] call _reject};
if ((getPosASL _unit) vectorDistance _ground > 5) exitWith {["Supporting surface is too far away"] call _reject};
// An underside is not a standing surface. No arbitrary slope/terrain-height gate.
if ((_up select 2) <= 0) exitWith {["Aim at the upper side of the surface"] call _reject};
[_ground,_up]
