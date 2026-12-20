#include "\z\fieldlink\addons\main\script_function.hpp"
if (is3DEN) exitWith {};
if (isServer) then {fieldlink_broadcast_stations = [];} else {fieldlink_broadcast_stations = missionNamespace getVariable ["fieldlink_broadcast_stations",[]];};
fieldlink_broadcast_held = false;
if (hasInterface) then {fieldlink_broadcast_scanResults = [[],[]];};
fieldlink_broadcast_folderApplied = "__unset__";
fieldlink_broadcast_probes = [];fieldlink_broadcast_probeHandle = scriptNull;
if (isServer) then {
 publicVariable "fieldlink_broadcast_stations";
 // Subscribe before the one-time catch-up so creations cannot fall between them.
 addMissionEventHandler ["EntityCreated",{
  params ["_object"];
  if (!isNull _object && {_object isKindOf "RuggedTerminal_01_communications_hub_F"}) then {
   [FIELDLINK_FUNC(broadcast,register),[_object]] call CBA_fnc_execNextFrame;
  };
 }];
 private _started=diag_tickTime;
 {[_x] call FIELDLINK_FUNC(broadcast,register);} forEach allMissionObjects "RuggedTerminal_01_communications_hub_F";
 ["startup_discovery",_started] call FIELDLINK_FUNC(main,timing);
 addMissionEventHandler ["EntityDeleted",{params ["_object"];private _id=_object getVariable ["fieldlink_broadcast_id",0];if (_id>0) then {FIELDLINK_EXTENSION callExtension format ["broadcast remove %1",_id];};}];
};
[{private _started=diag_tickTime;call FIELDLINK_FUNC(broadcast,tick);["tick_total",_started] call FIELDLINK_FUNC(main,timing);},0.5,[]] call CBA_fnc_addPerFrameHandler;
[{"Fieldlink broadcast stations initialized."}] call FIELDLINK_FUNC(main,rptLog);
