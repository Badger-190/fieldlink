#include "..\script_component.hpp"
if (!isServer) exitWith {};
// Radio profiles already include their per-type multiplier; keep the native global factor at one.
private _settings = [FIELDLINK_VAR(radios,propagationMode),5000,FIELDLINK_VAR(radios,terrainCoefficient),FIELDLINK_VAR(radios,buildingLoss),FIELDLINK_VAR(radios,woodlandLoss),FIELDLINK_VAR(radios,shortRangeCoefficient),FIELDLINK_VAR(radios,longRangeCoefficient),FIELDLINK_VAR(radios,vehicleRangeCoefficient)];
FIELDLINK_EXTENSION callExtension format ["radio_model %1 %2 %3",_settings select 0,_settings select 1,str _settings];
private _towerEnabled = FIELDLINK_VAR(radios,towerMode) == 1 && {FIELDLINK_VAR(radios,towerRangeCoefficient) > 0};
private _towerStrengths = [FIELDLINK_VAR(radios,towerTerrainCoefficient),FIELDLINK_VAR(radios,towerBuildingLoss),FIELDLINK_VAR(radios,towerWoodlandLoss)];
if (!FIELDLINK_VAR(radios,towerOcclusion)) then {_towerStrengths = [0,0,0];};
FIELDLINK_EXTENSION callExtension format ["tower_policy %1 %2 %3 %4",parseNumber _towerEnabled,parseNumber FIELDLINK_VAR(radios,towerCleanAudio),FIELDLINK_TOWER_RANGE * FIELDLINK_VAR(radios,towerRangeCoefficient),str _towerStrengths];
if ((_settings select 0) == 0 && {!_towerEnabled}) exitWith {};
private _raw = FIELDLINK_EXTENSION callExtension "radio_paths";
if ((_raw select [0,1]) != "[") exitWith {};
{
    _x params ["_sender","_receiver","_from","_to"];
    private _source = FIELDLINK_VAR(voice,sessions) getOrDefault [_sender,objNull];
    private _listener = FIELDLINK_VAR(voice,sessions) getOrDefault [_receiver,objNull];
    if (isNull _listener) then {_listener = (FIELDLINK_VAR(radios,vehicleReceivers) getOrDefault [_receiver,[objNull,""]]) select 0;};
    if (isNull _source) then {_source = FIELDLINK_VAR(radios,towerObjects) getOrDefault [_sender,objNull];};
    if (isNull _listener) then {_listener = FIELDLINK_VAR(radios,towerObjects) getOrDefault [_receiver,objNull];};
    private _towerLink = _sender in FIELDLINK_VAR(radios,towerObjects) || {_receiver in FIELDLINK_VAR(radios,towerObjects)};
    private _strengths = if (_towerLink) then {_towerStrengths} else {_settings select [2,3]};
    private _loss = 0;
    if (_strengths isNotEqualTo [0,0,0]) then {_loss = [_from,_to,_source,_listener,_strengths] call FIELDLINK_FUNC(radios,pathLoss);};
    FIELDLINK_EXTENSION callExtension format ["radio_path %1 %2 %3",_sender,_receiver,_loss];
} forEach (parseSimpleArray _raw);
if (count FIELDLINK_VAR(radios,forestCache) > 4096) then {FIELDLINK_VAR(radios,forestCache) = createHashMap;};
