#include "\z\fieldlink\addons\main\script_function.hpp"
// No extension polling or RPT formatting while debugging is disabled.
if !(missionNamespace getVariable ["fieldlink_main_rptDebug",false]) exitWith {};
if (diag_tickTime < (missionNamespace getVariable ["fieldlink_broadcast_audioReportAt",0])) exitWith {};
fieldlink_broadcast_audioReportAt=diag_tickTime+5;
if (isServer) then {
 private _sender=parseSimpleArray (FIELDLINK_EXTENSION callExtension "broadcast diagnostics");
 if (count _sender==6) then {
  [{format ["Fieldlink broadcast sender: ticks=%1 lateResets=%2 peakLateMs=%3 emitted=%4 emptyPlaying=%5 errors=%6",_sender select 0,_sender select 1,_sender select 2,_sender select 3,_sender select 4,_sender select 5]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
if (hasInterface) then {
 private _audio=parseSimpleArray (FIELDLINK_EXTENSION callExtension "music diagnostics");
 if (count _audio==7) then {
  private _previous=missionNamespace getVariable ["fieldlink_broadcast_audioPrevious",_audio];
  private _starved=((_audio select 5)-(_previous select 5)) max 0;
  private _underruns=((_audio select 6)-(_previous select 6)) max 0;
  missionNamespace setVariable ["fieldlink_broadcast_audioPrevious",_audio];
  [{format ["Fieldlink music buffers: ready=%1 sent=%2 received=%3 mixed=%4 starved=%5 (+%6) deviceUnderruns=%7 (+%8) error=%9",_audio select 0,_audio select 1,_audio select 2,_audio select 3,_audio select 5,_starved,_audio select 6,_underruns,_audio select 4]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
