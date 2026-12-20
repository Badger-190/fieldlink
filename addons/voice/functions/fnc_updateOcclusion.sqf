#include "\z\fieldlink\addons\main\script_function.hpp"
private _raw = FIELDLINK_EXTENSION callExtension "sources";
if ((_raw select [0,1]) != "[") exitWith {};
private _players = allPlayers;
private _nextCache = createHashMap;
{
    _x params ["_id", "_xPos", "_yPos", "_zPos", "_debug",["_emitter",""],["_listenIndex",0]];
    if (_emitter == "") then {_emitter = _id;};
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
    private _from = [_xPos,_yPos,_zPos];
    if (isNull _source && {!_debug}) then {
        // World radio peer IDs are distinct from player and built-in vehicle IDs.
        // Resolve their physical object so it cannot obstruct its own loudspeaker.
        private _near = nearestObjects [ASLToAGL _from,["CAManBase","fieldlink_radio_station","WeaponHolder","GroundWeaponHolder","WeaponHolderSimulated","Bag_Base"],4];
        private _index = _near findIf {((_x getVariable ["fieldlink_worldEntries",[]]) findIf {(_x param [3,""]) == _emitter}) >= 0};
        if (_index >= 0) then {_source = _near select _index;};
    };
    private _listeners = missionNamespace getVariable [FIELDLINK_QVAR(voice,zeusListeners),[[eyePos player,player]]];
    private _listener = _listeners param [_listenIndex,[eyePos player,player]];
    _listener params ["_to","_listenerObject"];
    private _body = attachedTo _source; if (isNull _body) then {_body = _source;};
    private _context = [_emitter,_source,_body,objectParent _body,objectParent _listenerObject,isTurnedOut _listenerObject,_listenIndex];
    private _cached = FIELDLINK_VAR(voice,occlusionCache) getOrDefault [_id,[]];
    private _reuse = count _cached == 5 && {diag_tickTime < (_cached select 0)} && {_context isEqualTo (_cached select 4)} && {_from distance (_cached select 2) < 0.25} && {_to distance (_cached select 3) < 0.25};
    if (!_reuse) then {
        private _probe = [_from,_to,_source,_listenerObject] call FIELDLINK_FUNC(voice,obstruction);
        [_from,_source,_emitter,_listenIndex,_probe] call FIELDLINK_FUNC(voice,routeHints);
        _cached = [diag_tickTime + FIELDLINK_VOICE_OCCLUSION_INTERVAL,_probe,_from,_to,_context];
    };
    private _strength = _cached select 1;
    _nextCache set [_id, _cached];
    FIELDLINK_EXTENSION callExtension format ["occlusion %1 %2 %3 %4", _id, _strength select 0, _strength select 1, _strength select 2];
} forEach (parseSimpleArray _raw);
FIELDLINK_VAR(voice,occlusionCache) = _nextCache;
