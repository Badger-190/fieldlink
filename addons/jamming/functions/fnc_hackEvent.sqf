#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-local event + replicated counters for mission conditions.
params ["_target","_event",["_unit",objNull],["_reason",""]];
if (!isServer || {isNull _target}) exitWith {};
private _key = "fieldlink_hacking_"+_event+"Count";
_target setVariable [_key,(_target getVariable [_key,0])+1,true];
private _side = if (isNull _unit) then {sideUnknown} else {side group _unit};
_target setVariable ["fieldlink_hacking_lastEvent",[_event,_unit,_side,serverTime,_reason],true];
["fieldlink_hacking_event",[_target,_event,_unit,_side,_reason]] call CBA_fnc_localEvent;
{
 private _module = _x;
 if (!isNull _module && {(_module getVariable ["Event","success"]) == _event}) then {
  private _sources = synchronizedObjects _module;
  private _match = _sources findIf {
   _x isEqualTo _target || {(_x getVariable ["fieldlink_hacking_target",objNull]) isEqualTo _target} ||
   {_target in (_x getVariable ["fieldlink_hacking_targets",[]])}
  };
  if (_match >= 0) then {
   {
    if (typeOf _x == "fieldlink_communicationIntelModule") then {
     if (isNil {_x getVariable "fieldlink_hacking_intelId"}) then {
      [_x,_x getVariable ["Title","Communication Intel"],_x getVariable ["Contents",""],true,[_x] call fieldlink_fnc_jamming_intelModuleAudio] call fieldlink_fnc_jamming_intelRegister;
     };
     [_x,_side,_unit] call fieldlink_fnc_jamming_intelAward;
    };
    if (_x isKindOf "EmptyDetector") then {_x setVariable ["fieldlink_hacking_pending",(_x getVariable ["fieldlink_hacking_pending",0])+1];};
   } forEach _sources;
  };
 };
} forEach (missionNamespace getVariable ["fieldlink_hacking_eventModules",[]]);
