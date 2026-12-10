#include "..\script_component.hpp"
// An overhead surface alone can be an awning or bridge. Require lateral enclosure too.
// Inspect geometry at the acoustic position, including the fixed debug speaker position.
params ["_position", ["_body", objNull]];
private _roof = lineIntersectsSurfaces [_position, _position vectorAdd [0,0,25], _body, objNull, true, 8, "GEOM", "VIEW"];
private _solid = {
    params ["_hit"];
    _hit params ["_point", "_normal", "_object", "_parent"];
    (!isNull _object || {!isNull _parent}) && {!(_object isKindOf "CAManBase")} && {!(_parent isKindOf "CAManBase")}
};
private _roofIndex = _roof findIf {[_x] call _solid};
if (_roofIndex < 0) exitWith {false};
private _roofHit = _roof select _roofIndex;
private _roofObject = _roofHit select 3;
if (isNull _roofObject) then {_roofObject = _roofHit select 2;};
private _radius = ((((_roofHit select 0) distance _position) * 2 + 4) max 8) min 20;
private _sides = 0;
{
    private _end = _position vectorAdd [sin _x * _radius, cos _x * _radius, 0];
    private _hits = lineIntersectsSurfaces [_position, _end, _body, objNull, true, 8, "GEOM", "VIEW"];
    // Nearby walls must belong to the roof's structure, not houses across the street.
    if ((_hits findIf {[_x] call _solid && {(_x select 2) isEqualTo _roofObject || {(_x select 3) isEqualTo _roofObject}}}) >= 0) then {_sides = _sides + 1;};
} forEach [0,45,90,135,180,225,270,315];
_sides >= 6
