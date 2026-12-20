#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
{
 private _tower = (missionNamespace getVariable ["fieldlink_radios_towerObjects",createHashMap]) get _x;
 private _anchor = _tower getVariable ["fieldlink_hacking_anchor",objNull];
 if (!isNull _anchor) then {
  private _available = alive _tower && {!isObjectHidden _tower};
  if (_available isNotEqualTo (_anchor getVariable ["fieldlink_hacking_available",true])) then {_anchor setVariable ["fieldlink_hacking_available",_available,true];};
 };
 private _at = _tower getVariable ["fieldlink_hacking_recoverAt",-1];
 if (_at >= 0 && {serverTime >= _at}) then {
  if (alive _tower) then {[_tower,false,false,0,objNull,"timer"] call fieldlink_fnc_jamming_towerSet;} else {_tower setVariable ["fieldlink_hacking_recoverAt",-1];};
 };
} forEach (keys (missionNamespace getVariable ["fieldlink_radios_towerObjects",createHashMap]));
{
 private _trigger = _x;
 if (!isNull _trigger) then {
  private _phase = _trigger getVariable ["fieldlink_hacking_phase",0];
  switch (_phase) do {
   case 0: {
    private _pending = _trigger getVariable ["fieldlink_hacking_pending",0];
    if (_pending > 0) then {
     _trigger setVariable ["fieldlink_hacking_pending",_pending-1];
     _trigger setVariable ["fieldlink_hacking_pulse",true];
     _trigger setVariable ["fieldlink_hacking_phase",1];
    };
   };
   case 1: {
    if (triggerActivated _trigger) then {
     _trigger setVariable ["fieldlink_hacking_pulse",false];
     _trigger setVariable ["fieldlink_hacking_phase",[3,2] select (_trigger getVariable ["fieldlink_hacking_repeat",false])];
    };
   };
   case 2: {if (!triggerActivated _trigger) then {_trigger setVariable ["fieldlink_hacking_phase",0];};};
  };
 };
} forEach (missionNamespace getVariable ["fieldlink_hacking_triggers",[]]);
if (diag_tickTime < (missionNamespace getVariable ["fieldlink_hacking_nextIntelSync",0])) exitWith {};
fieldlink_hacking_nextIntelSync = diag_tickTime+2;
{
 private _unit = _x;private _side = side group _unit;private _records = [];
 {
  private _record = (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]) get _x;
  if (_side in (_record select 2)) then {_records pushBack [_x,_record select 0,_record select 1,(_record param [3,[]]) isNotEqualTo []];};
 } forEach (keys (missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap]));
 private _snapshot = [owner _unit,_side,_records];
 if (_snapshot isNotEqualTo (_unit getVariable ["fieldlink_hacking_intelSent",[]])) then {
  _unit setVariable ["fieldlink_hacking_intelSent",_snapshot];
  ["intelRecords",_records] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
 };
} forEach allPlayers;
