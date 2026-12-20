#include "\z\fieldlink\addons\main\script_function.hpp"
// Scheduled, bounded jammer-to-receiver RF probes. Never alter acoustic state.
if (!isServer || {!canSuspend} || {is3DEN}) exitWith {};
private _raw = FIELDLINK_EXTENSION callExtension "jamming_paths";
if ((_raw select [0,1]) != "[") exitWith {};
private _requests = parseSimpleArray _raw;
private _started = diag_tickTime;
{
 _x params ["_jammerId","_receiver","_from","_to"];
 private _source = fieldlink_jamming_registry getOrDefault [_jammerId,objNull];
 private _listener = FIELDLINK_VAR(voice,sessions) getOrDefault [_receiver,objNull];
 if (isNull _listener) then {_listener = (FIELDLINK_VAR(radios,vehicleReceivers) getOrDefault [_receiver,[objNull,""]]) select 0;};
 if (isNull _listener) then {_listener = FIELDLINK_VAR(radios,towerObjects) getOrDefault [_receiver,objNull];};
 if (!isNull _source && {alive _source}) then {
  private _loss = [_from,_to,_source,_listener,[FIELDLINK_VAR(radios,terrainCoefficient),FIELDLINK_VAR(radios,buildingLoss),FIELDLINK_VAR(radios,woodlandLoss)],FIELDLINK_VAR(radios,frequencyStrength),FIELDLINK_VAR(radios,antennaStrength)] call FIELDLINK_FUNC(radios,pathLoss);
  FIELDLINK_EXTENSION callExtension format ["jamming_path %1 %2 %3 %4 %5 %6 %7 %8 %9 %10",_jammerId toFixed 0,_receiver,_from select 0,_from select 1,_from select 2,_to select 0,_to select 1,_to select 2,_loss select 0,_loss select 1];
 };
 uiSleep 0.01;
} forEach (_requests select [0,4]);
if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false] && {diag_tickTime >= (missionNamespace getVariable ["fieldlink_jamming_nextPerfLog",0])}) then {
 fieldlink_jamming_nextPerfLog = diag_tickTime+10;
 [{format ["Fieldlink jamming probes: mode=%1 requests=%2 scheduledElapsedMs=%3 fpsMin=%4",missionNamespace getVariable ["fieldlink_jamming_mode",1],count _requests,(diag_tickTime-_started)*1000,diag_fpsMin]}] call FIELDLINK_FUNC(main,rptLog);
};
