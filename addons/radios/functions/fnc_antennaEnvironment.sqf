#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only RF endpoint estimate in equivalent metres. Does not alter acoustic state.
params ["_object","_position"];
if (isNull _object) exitWith {0};
private _person = _object isKindOf "CAManBase";
private _parent = objectParent _object;
private _turnedOut = _person && {isTurnedOut _object};
private _cached = _object getVariable [FIELDLINK_QVAR(radios,antennaCache),[]];
if (count _cached == 5 && {diag_tickTime < (_cached select 0)} && {_position distance (_cached select 1) < 3} && {_parent isEqualTo (_cached select 2)} && {_turnedOut isEqualTo (_cached select 3)}) exitWith {_cached select 4};
private _loss = 0;
// Carried sets inherit cabin shielding. A vehicle/tower object represents an external antenna.
if (_person && {!isNull _parent}) then {
    private _profile = [_object] call FIELDLINK_FUNC(voice,vehicleProfile);
    if (!(_profile select 2)) then {
        _loss = switch (_profile select 1) do {
            case FIELDLINK_CABIN_ARMOR: {800};
            case FIELDLINK_CABIN_CAR: {250};
            case FIELDLINK_CABIN_AIR: {350};
            default {0};
        };
    };
};
// Roof plus walls of the same house avoids treating a lone canopy as indoors.
private _roof = lineIntersectsSurfaces [_position,_position vectorAdd [0,0,30],_object,_parent,true,1,"GEOM","VIEW"];
if (_roof isNotEqualTo []) then {
    private _house = (_roof select 0) select 2;
    if (!isNull _house && {_house isKindOf "House"}) then {
        private _walls = 0;
        {
            private _hits = lineIntersectsSurfaces [_position,_position vectorAdd _x,_object,_parent,true,1,"GEOM","VIEW"];
            if (_hits isNotEqualTo [] && {((_hits select 0) select 2) isEqualTo _house}) then {_walls = _walls + 1;};
        } forEach [[20,0,0],[-20,0,0],[0,20,0],[0,-20,0]];
        if (_walls >= 2) then {_loss = _loss + 150;};
    };
};
// Only nearby foliage above the actual antenna contributes endpoint cover.
private _trees = nearestTerrainObjects [ASLToAGL _position,["TREE","SMALL TREE","BUSH"],20,false];
private _cover = 0;
{
    private _bounds = boundingBoxReal _x;
    private _top = ((getPosASL _x) select 2) + (((_bounds select 1) select 2) max 0);
    if ((_position select 2) < _top) then {_cover = _cover + 1;};
} forEach (_trees select [0,12]);
_loss = _loss + (_cover min 8) * 20;
_object setVariable [FIELDLINK_QVAR(radios,antennaCache),[diag_tickTime + 2,+_position,_parent,_turnedOut,_loss]];
_loss
