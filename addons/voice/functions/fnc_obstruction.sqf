#include "\z\fieldlink\addons\main\script_function.hpp"
// ASL endpoints. Original geometry approximation, not an acoustic room simulation.
params ["_from", "_to", ["_source", objNull], ["_listener", objNull]];
// A belt emitter belongs to its wearer, who may in turn be inside a vehicle.
private _sourceBody = attachedTo _source;
if (isNull _sourceBody) then {_sourceBody = _source;};
private _sourceVehicle = objectParent _sourceBody;
private _listenerVehicle = objectParent _listener;
if (_sourceBody isKindOf "LandVehicle" || {_sourceBody isKindOf "Air"} || {_sourceBody isKindOf "Ship"}) then {_sourceVehicle = _sourceBody;};
if (_listener isKindOf "LandVehicle" || {_listener isKindOf "Air"} || {_listener isKindOf "Ship"}) then {_listenerVehicle = _listener;};
private _sharedCabin = !isNull _sourceVehicle && {_sourceVehicle isEqualTo _listenerVehicle};
if (_sharedCabin) exitWith {[0,0,1]};
private _ignoreSource = [_sourceVehicle,_sourceBody] select isNull _sourceVehicle;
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
    private _barriers = 0;
    {
        _x params ["_position", "_normal", "_object", "_parent"];
        // Bodies and the diagnostic marker must not muffle speech.
        if (!(_object isKindOf "CAManBase") && {!(_parent isKindOf "CAManBase")} && {_object != _source || {isNull _source}} && {_object != _listener || {isNull _listener}}) then {
            // Merge front/back faces of a thin wall and duplicate reverse-ray hits.
            private _body = [_parent,_object] select isNull _parent;
            if ((_surfaces findIf {(_x select 0) isEqualTo _body && {(_x select 1) distance _position < 0.75}}) < 0) then {
                _surfaces pushBack [_body,_position];
                private _bounds = boundingBoxReal _body;
                private _dimensions = if (isNull _body) then {[]} else {(_bounds select 1) vectorDiff (_bounds select 0)};
                _barriers = _barriers + ([_body isKindOf "House" || {_body isKindOf "Wall"},_body isKindOf "AllVehicles",_dimensions] call FIELDLINK_FUNC(voice,obstructionWeight));
            };
        };
    } forEach _hits;
    _barriers = _barriers min 3;
    if (terrainIntersectASL [_a, _b]) then {_barriers = 3; _terrainBlocked = true;};
    _strength = _strength + _barriers;
} forEach [0, -0.35, 0.35];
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
