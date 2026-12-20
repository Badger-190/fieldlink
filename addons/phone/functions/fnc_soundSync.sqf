#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_rings"];
FIELDLINK_VAR(phone,audibleRings) = _rings;
FIELDLINK_VAR(phone,audibleAt) = diag_tickTime;
// AI hearing is deliberately modest and local to the AI owner. Vibrate is silent.
if (diag_tickTime-(missionNamespace getVariable [FIELDLINK_QVAR(phone,aiHearAt),-10]) >= 4) then {
 FIELDLINK_VAR(phone,aiHearAt) = diag_tickTime;
 {
  _x params ["_source","","","_prefs"];
  private _volume = _prefs select 2;
  if (!isNull _source && {alive _source} && {_volume > 0}) then {
   {if (local _x && {!isPlayer _x} && {alive _x} && {_x distance _source < 8*_volume} && {side group _x getFriend side group _source < .6}) then {_x reveal [_source,1.5];};} forEach allUnits;
  };
 } forEach _rings;
};
