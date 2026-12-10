#include "..\script_component.hpp"
// ASL endpoints. Original geometry approximation, not an acoustic room simulation.
params ["_from", "_to", ["_source", objNull], ["_listener", objNull]];
private _sourceVehicle = objectParent _source;
private _listenerVehicle = objectParent _listener;
private _sharedCabin = !isNull _sourceVehicle && {_sourceVehicle isEqualTo _listenerVehicle};
if (_sharedCabin) exitWith {[0,0,1]};
private _ignoreSource = [_sourceVehicle,_source] select isNull _sourceVehicle;
private _ignoreListener = [_listenerVehicle,_listener] select isNull _listenerVehicle;
private _direction = vectorNormalized (_to vectorDiff _from);
private _side = vectorNormalized ((_direction vectorCrossProduct [0,0,1]) vectorAdd [0.001,0,0]);
private _strength = 0;
private _terrainBlocked = false;
{
    private _offset = _side vectorMultiply _x;
    private _a = _from vectorAdd _offset;
    private _b = _to vectorAdd _offset;
    // Both directions handle models whose back-facing surfaces are not returned.
    private _hits = lineIntersectsSurfaces [_a, _b, _ignoreSource, _ignoreListener, true, 12, "GEOM", "VIEW", false];
    _hits append (lineIntersectsSurfaces [_b, _a, _ignoreSource, _ignoreListener, true, 12, "GEOM", "VIEW", false]);
    private _surfaces = [];
    {
        _x params ["_position", "_normal", "_object", "_parent"];
        // Bodies and the diagnostic marker must not muffle speech.
        if (!(_object isKindOf "CAManBase") && {!(_parent isKindOf "CAManBase")} && {_object != _source || {isNull _source}} && {_object != _listener || {isNull _listener}}) then {
            // Merge front/back faces of a thin wall and duplicate reverse-ray hits.
            if ((_surfaces findIf {_x distance _position < 0.75}) < 0) then {_surfaces pushBack _position;};
        };
    } forEach _hits;
    private _barriers = (count _surfaces) min 3;
    if (terrainIntersectASL [_a, _b]) then {_barriers = 3; _terrainBlocked = true;};
    _strength = _strength + _barriers;
} forEach [0, -0.2, 0.2];
_strength = (_strength / 3) min 3;
// Return independent range strength, filter strength and volume multiplier.
if (_strength <= 0) exitWith {[0,0,1]};
if (_terrainBlocked) exitWith {[_strength, _strength, 0.8 ^ _strength]};
private _sourceInside = [_from, _ignoreSource] call FIELDLINK_FUNC(voice,enclosed);
private _listenerInside = [_to, _ignoreListener] call FIELDLINK_FUNC(voice,enclosed);
// Outdoor sound can travel around the obstruction. Do not multiply every wall crossed
// by the straight ray as if both people were speaking through sealed rooms.
if (!_sourceInside && {!_listenerInside}) exitWith {
    [_strength min FIELDLINK_VOICE_OUTDOOR_OBSTRUCTION, _strength min 1, FIELDLINK_VOICE_OUTDOOR_GAIN ^ (_strength min 1)]
};
[_strength, _strength, 0.8 ^ _strength]
