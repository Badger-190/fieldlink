#include "..\script_component.hpp"
// Original bounded approximation. Returns equivalent additional path distance.
params ["_from","_to",["_source",objNull],["_listener",objNull],["_strengths",[FIELDLINK_VAR(radios,terrainCoefficient),FIELDLINK_VAR(radios,buildingLoss),FIELDLINK_VAR(radios,woodlandLoss)]]];
_strengths params ["_terrainCoefficient","_buildingLoss","_woodlandLoss"];
if (!isNull objectParent _source) then {_source = objectParent _source;};
if (!isNull objectParent _listener) then {_listener = objectParent _listener;};
private _distance = _from distance _to;
if (_distance < 1) exitWith {0};
private _delta = _to vectorDiff _from;
private _terrain = 0;
if (_terrainCoefficient > 0 && {terrainIntersectASL [_from,_to]}) then {
    private _height = 5;
    for "_i" from 1 to 63 do {
        private _point = _from vectorAdd (_delta vectorMultiply (_i / 64));
        _height = _height max ((getTerrainHeightASL [_point select 0,_point select 1]) - (_point select 2));
    };
    _terrain = _height * _terrainCoefficient * 10;
};
private _objects = [];
if (_buildingLoss > 0) then {
    private _segments = ceil (_distance / 1000);
    for "_i" from 0 to (_segments - 1) do {
        private _a = _from vectorAdd (_delta vectorMultiply (_i / _segments));
        private _b = _from vectorAdd (_delta vectorMultiply ((_i + 1) / _segments));
        {
            _x params ["_position","_normal","_object","_parent"];
            private _hit = [_parent,_object] select (isNull _parent);
            if (!isNull _hit && {_hit != _source} && {_hit != _listener} && {!(_hit isKindOf "CAManBase")} && {!(_hit isKindOf "Sign_Sphere25cm_F")}) then {
                private _model = toLower ((getModelInfo _hit) param [0,""]);
                // Foliage is accounted for by the density samples below, not as walls.
                if ((_model find "tree") < 0 && {(_model find "bush") < 0} && {(_model select [0,2]) != "t_"} && {(_model select [0,2]) != "b_"}) then {_objects pushBackUnique _hit;};
            };
        } forEach (lineIntersectsSurfaces [_a,_b,_source,_listener,true,12,"GEOM","VIEW",false]);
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
(_terrain + (count _objects) * _buildingLoss + _woodland * _woodlandLoss) min 100000
