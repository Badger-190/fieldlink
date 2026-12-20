#include "\z\fieldlink\addons\main\script_function.hpp"
// Original bounded approximation. Returns equivalent additional path distance.
params ["_from","_to",["_source",objNull],["_listener",objNull],["_strengths",[FIELDLINK_VAR(radios,terrainCoefficient),FIELDLINK_VAR(radios,buildingLoss),FIELDLINK_VAR(radios,woodlandLoss)]], ["_frequencyStrength",1], ["_environmentStrength",1]];
_strengths params ["_terrainCoefficient","_buildingLoss","_woodlandLoss"];
private _environment = 0;
if (_environmentStrength > 0) then {
    _environment = (([_source,_from] call FIELDLINK_FUNC(radios,antennaEnvironment)) + ([_listener,_to] call FIELDLINK_FUNC(radios,antennaEnvironment))) * _environmentStrength;
};
if (!isNull objectParent _source) then {_source = objectParent _source;};
if (!isNull objectParent _listener) then {_listener = objectParent _listener;};
private _distance = _from distance _to;
if (_distance < 1) exitWith {[0,0]};
private _delta = _to vectorDiff _from;
private _terrain = 0;
private _edge = 0;
if (_terrainCoefficient > 0 && {terrainIntersectASL [_from,_to]}) then {
    private _height = 5;
    // Keep roughly 40 m spacing, bounded to 256 intervals on long links.
    private _intervals = (ceil (_distance / 40)) max 64 min 256;
    for "_i" from 1 to (_intervals-1) do {
        private _point = _from vectorAdd (_delta vectorMultiply (_i / _intervals));
        private _clearance = (getTerrainHeightASL [_point select 0,_point select 1]) - (_point select 2);
        _height = _height max _clearance;
        // Dominant knife edge at 100 MHz. Position matters as well as ridge height.
        private _d1 = _distance * _i / _intervals;
        _edge = _edge max (_clearance * sqrt (2 * _distance / (3 * _d1 * (_distance - _d1))));
    };
    _terrain = _height * _terrainCoefficient * 10;
    _edge = _edge max (5 * sqrt (8 / (3 * _distance)));
};
private _objects = [];
if (_buildingLoss > 0) then {
    private _segments = ceil (_distance / 1000);
    for "_i" from 0 to (_segments - 1) do {
        private _a = _from vectorAdd (_delta vectorMultiply (_i / _segments));
        private _b = _from vectorAdd (_delta vectorMultiply ((_i + 1) / _segments));
        private _hits = lineIntersectsSurfaces [_a,_b,_source,_listener,true,12,"GEOM","VIEW",false];
        _hits append (lineIntersectsSurfaces [_b,_a,_source,_listener,true,12,"GEOM","VIEW",false]);
        {
            _x params ["_position","_normal","_object","_parent"];
            private _hit = [_parent,_object] select (isNull _parent);
            if (!isNull _hit && {_hit != _source} && {_hit != _listener} && {!(_hit isKindOf "CAManBase")} && {!(_hit isKindOf "Sign_Sphere25cm_F")}) then {
                private _model = toLower ((getModelInfo _hit) param [0,""]);
                // Foliage is accounted for by the density samples below, not as walls.
                if ((_model find "tree") < 0 && {(_model find "bush") < 0} && {(_model select [0,2]) != "t_"} && {(_model select [0,2]) != "b_"}) then {_objects pushBackUnique _hit;};
            };
        } forEach _hits;
    };
};
private _woodland = 0;
if (_woodlandLoss > 0) then {
    private _samples = (ceil (_distance / 100)) max 2 min 24;
    for "_i" from 0 to (_samples - 1) do {
        private _point = _from vectorAdd (_delta vectorMultiply ((_i + 0.5) / _samples));
        if ((_point select 2) < (getTerrainHeightASL [_point select 0,_point select 1]) + 20) then {
            private _key = str [floor ((_point select 0) / 40),floor ((_point select 1) / 40)];
            private _cached = FIELDLINK_VAR(radios,forestCache) getOrDefault [_key,[-100,0]];
            if (diag_tickTime - (_cached select 0) > 10) then {
                private _trees = nearestTerrainObjects [[_point select 0,_point select 1,0],["TREE","SMALL TREE","BUSH"],25,false];
                _cached = [diag_tickTime,((count _trees) / 8) min 1];
                FIELDLINK_VAR(radios,forestCache) set [_key,_cached];
            };
            _woodland = _woodland + (_cached select 1) * _distance / _samples;
        };
    };
};
[_terrain,_edge,_terrainCoefficient,(count _objects) * _buildingLoss + _woodland * _woodlandLoss,_environment,_frequencyStrength] call FIELDLINK_FUNC(radios,pathSpectrum)
