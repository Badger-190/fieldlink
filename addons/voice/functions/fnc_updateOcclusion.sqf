#include "..\script_component.hpp"
private _raw = FIELDLINK_EXTENSION callExtension "sources";
if ((_raw select [0,1]) != "[") exitWith {};
private _players = allPlayers;
private _nextCache = createHashMap;
{
    _x params ["_id", "_xPos", "_yPos", "_zPos", "_debug",["_emitter",""]];
    if (_emitter == "") then {_emitter = _id;};
    private _cached = FIELDLINK_VAR(voice,occlusionCache) getOrDefault [_id, [0,[0,0,1]]];
    private _strength = _cached select 1;
    if (diag_tickTime >= (_cached select 0)) then {
    private _source = objNull;
    if (_debug) then {
        _source = FIELDLINK_VAR(voice,debugObject);
    } else {
        private _index = _players findIf {(_x getVariable [FIELDLINK_QVAR(voice,peerId), ""]) isEqualTo _emitter};
        if (_index >= 0) then {_source = _players select _index;} else {
            private _vehicles = vehicles;
            private _vehicleIndex = _vehicles findIf {_emitter in (_x getVariable [FIELDLINK_QVAR(radios,speakerPeers),[]])};
            if (_vehicleIndex >= 0) then {_source = _vehicles select _vehicleIndex;};
        };
    };
    _strength = [[_xPos,_yPos,_zPos], eyePos player, _source, player] call FIELDLINK_FUNC(voice,obstruction);
    _cached = [diag_tickTime + FIELDLINK_VOICE_OCCLUSION_INTERVAL, _strength];
    };
    _nextCache set [_id, _cached];
    FIELDLINK_EXTENSION callExtension format ["occlusion %1 %2 %3 %4", _id, _strength select 0, _strength select 1, _strength select 2];
} forEach (parseSimpleArray _raw);
FIELDLINK_VAR(voice,occlusionCache) = _nextCache;
