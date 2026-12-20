#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-owned diagnostic markers. Only changed markers are broadcast.
if (!isServer) exitWith {};
private _cache = FIELDLINK_VAR(radios,towerMarkers);
private _keep = [];
if (FIELDLINK_VAR(radios,towerDebugMarkers)) then {
    {
        private _tower = _y;
        if (!isNull _tower) then {
            private _id = _x;
            _keep pushBack _id;
            private _position = getPosATL _tower;
            private _operational = alive _tower && {!isObjectHidden _tower} && {!(_tower getVariable ["fieldlink_hacking_disabled",false])};
            private _enabled = FIELDLINK_VAR(radios,towerMode) == 1 && {FIELDLINK_VAR(radios,towerRangeCoefficient) > 0};
            private _range = FIELDLINK_TOWER_RANGE * FIELDLINK_VAR(radios,towerRangeCoefficient);
            private _state = [_position,_operational,_enabled,_range];
            if (_state isNotEqualTo (_cache getOrDefault [_id,[]])) then {
                private _center = format ["fieldlink_tower_debug_%1_center",_id];
                private _circle = format ["fieldlink_tower_debug_%1_range",_id];
                if (!(_id in _cache)) then {
                    createMarker [_center,_position];
                    _center setMarkerTypeLocal "mil_dot";
                    createMarker [_circle,_position];
                    _circle setMarkerShapeLocal "ELLIPSE";
                    _circle setMarkerBrushLocal "Border";
                };
                _center setMarkerPosLocal _position;
                _circle setMarkerPosLocal _position;
                _circle setMarkerSizeLocal [_range,_range];
                private _color = if (!_operational) then {"ColorRed"} else {["ColorGrey","ColorBlue"] select _enabled};
                _center setMarkerColorLocal _color;
                _circle setMarkerColorLocal _color;
                _circle setMarkerAlpha ([0.25,1] select (_operational && {_enabled}));
                private _status = if (!_operational) then {"unavailable"} else {["relaying disabled",format ["%1 km full-strength radius (+500 m listener fade)",_range / 1000]] select _enabled};
                _center setMarkerText format ["%1 | %2",typeOf _tower,_status];
                _cache set [_id,_state];
            };
        };
    } forEach FIELDLINK_VAR(radios,towerObjects);
};
{
    if (!(_x in _keep)) then {
        deleteMarker format ["fieldlink_tower_debug_%1_center",_x];
        deleteMarker format ["fieldlink_tower_debug_%1_range",_x];
        _cache deleteAt _x;
    };
} forEach +(keys _cache);
