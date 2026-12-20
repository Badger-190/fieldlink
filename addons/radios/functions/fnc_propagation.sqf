#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
private _perfAt=diag_tickTime;
// Radio profiles already include their per-type multiplier; keep the native global factor at one.
private _settings = [FIELDLINK_VAR(radios,propagationMode),5000,FIELDLINK_VAR(radios,terrainCoefficient),FIELDLINK_VAR(radios,buildingLoss),FIELDLINK_VAR(radios,woodlandLoss),FIELDLINK_VAR(radios,shortRangeCoefficient),FIELDLINK_VAR(radios,longRangeCoefficient),FIELDLINK_VAR(radios,vehicleRangeCoefficient),FIELDLINK_VAR(radios,frequencyStrength),FIELDLINK_VAR(radios,antennaStrength)];
FIELDLINK_EXTENSION callExtension format ["radio_model %1 %2 %3",_settings select 0,_settings select 1,str _settings];
private _towerEnabled = FIELDLINK_VAR(radios,towerMode) == 1 && {FIELDLINK_VAR(radios,towerRangeCoefficient) > 0};
private _towerStrengths = [FIELDLINK_VAR(radios,towerTerrainCoefficient),FIELDLINK_VAR(radios,towerBuildingLoss),FIELDLINK_VAR(radios,towerWoodlandLoss)];
if (!FIELDLINK_VAR(radios,towerOcclusion)) then {_towerStrengths = [0,0,0];};
FIELDLINK_EXTENSION callExtension format ["tower_policy %1 %2 %3 %4",parseNumber _towerEnabled,parseNumber FIELDLINK_VAR(radios,towerCleanAudio),FIELDLINK_TOWER_RANGE * FIELDLINK_VAR(radios,towerRangeCoefficient),str [_towerStrengths,FIELDLINK_VAR(radios,towerFrequencyStrength),FIELDLINK_VAR(radios,towerAntennaStrength)]];
["rf_policy",_perfAt] call FIELDLINK_FUNC(main,timing);
if ((_settings select 0) == 0 && {!_towerEnabled}) exitWith {};
_perfAt=diag_tickTime;
private _raw = FIELDLINK_EXTENSION callExtension "radio_paths";
["rf_native_paths",_perfAt] call FIELDLINK_FUNC(main,timing);
if ((_raw select [0,1]) != "[") exitWith {};
{
    _x params ["_sender","_receiver","_from","_to"];
    private _source = FIELDLINK_VAR(voice,sessions) getOrDefault [_sender,objNull];
    private _listener = FIELDLINK_VAR(voice,sessions) getOrDefault [_receiver,objNull];
    if (isNull _listener) then {_listener = (FIELDLINK_VAR(radios,vehicleReceivers) getOrDefault [_receiver,[objNull,""]]) select 0;};
    if (isNull _source) then {_source = (FIELDLINK_VAR(radios,vehicleReceivers) getOrDefault [_sender,[objNull,""]]) select 0;};
    if (isNull _source) then {_source = FIELDLINK_VAR(radios,towerObjects) getOrDefault [_sender,objNull];};
    if (isNull _listener) then {_listener = FIELDLINK_VAR(radios,towerObjects) getOrDefault [_receiver,objNull];};
    private _towerLink = _sender in FIELDLINK_VAR(radios,towerObjects) || {_receiver in FIELDLINK_VAR(radios,towerObjects)};
    private _strengths = if (_towerLink) then {_towerStrengths} else {_settings select [2,3]};
    private _frequency = [FIELDLINK_VAR(radios,frequencyStrength),FIELDLINK_VAR(radios,towerFrequencyStrength)] select _towerLink;
    private _environment = [FIELDLINK_VAR(radios,antennaStrength),FIELDLINK_VAR(radios,towerAntennaStrength)] select _towerLink;
    private _enabled = if (_towerLink) then {FIELDLINK_VAR(radios,towerOcclusion)} else {(_settings select 0) == 1};
    private _started = diag_tickTime;
    private _loss = [0,0];
    if (_enabled) then {_loss = [_from,_to,_source,_listener,_strengths,_frequency,_environment] call FIELDLINK_FUNC(radios,pathLoss);};
    FIELDLINK_EXTENSION callExtension format ["radio_path %1 %2 %3 %4",_sender,_receiver,_loss select 0,_loss select 1];
    if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false] && {diag_tickTime > (missionNamespace getVariable [FIELDLINK_QVAR(radios,nextPathLog),0])}) then {
        FIELDLINK_VAR(radios,nextPathLog) = diag_tickTime + 10;
        [{format ["Fieldlink RF path %1 -> %2 mode=%3 tower=%4 loss30/512=%5 frequency=%6 surroundings=%7",_sender,_receiver,_settings select 0,_towerLink,_loss,_frequency,_environment]}] call FIELDLINK_FUNC(main,rptLog);
    };
    if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) then {
        fieldlink_radios_pathPeakMs = ((diag_tickTime-_started)*1000) max (missionNamespace getVariable ["fieldlink_radios_pathPeakMs",0]);
        if (diag_tickTime >= (missionNamespace getVariable ["fieldlink_radios_pathPerfLog",0])) then {
            fieldlink_radios_pathPerfLog = diag_tickTime+10;
            [{format ["Fieldlink RF work: peakPathElapsedMs=%1 fpsMin=%2",fieldlink_radios_pathPeakMs,diag_fpsMin]}] call FIELDLINK_FUNC(main,rptLog);
            fieldlink_radios_pathPeakMs = 0;
        };
    };
    // Avoid processing the entire geometry batch in one frame, even on fast machines.
    uiSleep 0.001;
} forEach (parseSimpleArray _raw);
if (count FIELDLINK_VAR(radios,forestCache) > 4096) then {FIELDLINK_VAR(radios,forestCache) = createHashMap;};
