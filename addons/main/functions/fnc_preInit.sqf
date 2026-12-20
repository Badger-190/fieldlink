#include "..\script_component.hpp"
// Local to each machine; server/mission overrides use the normal CBA controls.
[FIELDLINK_QVAR(main,rptDebug),"CHECKBOX",
 ["Enable RPT Debug","Write Fieldlink diagnostics to this machine's RPT. Off by default. Applies immediately; enable on the server for server logs and on a client for its client logs. Engine errors and other mods' logs are unaffected."],
 [FIELDLINK_SETTINGS_DEBUG,"Logging"],false,0,{
  private _handler=missionNamespace getVariable ["fieldlink_main_frameTimingEH",-1];
  if (_handler>=0) then {removeMissionEventHandler ["EachFrame",_handler];};
  missionNamespace setVariable ["fieldlink_main_frameTimingEH",-1];
  missionNamespace setVariable ["fieldlink_main_previousFrame",diag_tickTime];
  if (_this) then {
   missionNamespace setVariable ["fieldlink_main_frameTimingEH",addMissionEventHandler ["EachFrame",{call FIELDLINK_FUNC(main,frameTiming);}]];
   // Report the current radio/beacon state again after debugging is enabled.
   {missionNamespace setVariable [_x,nil];} forEach ["fieldlink_radioBridge_0","fieldlink_radioBridge_1","fieldlink_beacon_scanDiagnostic"];
   [{format ["Fieldlink RPT debug enabled: version=%1 server=%2 interface=%3",FIELDLINK_VERSION_TEXT,isServer,hasInterface]}] call FIELDLINK_FUNC(main,rptLog);
  };
 },false] call CBA_fnc_addSetting;
