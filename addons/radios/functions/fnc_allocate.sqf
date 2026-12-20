#include "\z\fieldlink\addons\main\script_function.hpp"
// Called by the authenticated server dispatcher. Pending identities are never recycled.
params ["_unit","_inventory"];
private _generic = _inventory select {[_x] call FIELDLINK_FUNC(radios,isPrototype) && {!([_unit,_x] call FIELDLINK_FUNC(main,empDisabled))}};
if (_generic isEqualTo [] || {serverTime - (_unit getVariable [FIELDLINK_QVAR(radios,lastAllocation),-10]) <= 1}) exitWith {["","",""]};
_unit setVariable [FIELDLINK_QVAR(radios,lastAllocation),serverTime];
private _pending = _unit getVariable ["fieldlink_radios_pendingAssignments",createHashMap];
private _existing = [];
{_existing append ([_x] call FIELDLINK_FUNC(radios,inventory));} forEach (allUnits + allDeadMen);
_existing append keys (missionNamespace getVariable ["fieldlink_radios_world",createHashMap]);
// Observing an issued identity confirms delivery even if its explicit ACK was lost.
{if ((_pending get _x) in _existing) then {_pending deleteAt _x;};} forEach keys _pending;
_unit setVariable ["fieldlink_radios_pendingAssignments",_pending];
private _base = _generic select 0;
private _assigned = _pending getOrDefault [_base,""];
private _notice = "";
if (_assigned == "") then {
 for "_i" from 1 to FIELDLINK_RADIO_POOL do {
  private _candidate = format ["%1_%2",_base,_i];
  if (isClass (configFile >> "CfgWeapons" >> _candidate) && {([_candidate] call FIELDLINK_FUNC(radios,family)) == _base} && {!(_candidate in FIELDLINK_VAR(radios,states))} && {!(_candidate in _existing)}) exitWith {
   FIELDLINK_VAR(radios,states) set [_candidate,[_candidate] call FIELDLINK_FUNC(radios,defaults)];
   _assigned = _candidate;_pending set [_base,_assigned];
   [{format ["Fieldlink radio assignment reserved: unit=%1 family=%2 identity=%3",netId _unit,_base,_assigned]}] call FIELDLINK_FUNC(main,rptLog);
  };
 };
} else {
 if (serverTime-(_unit getVariable ["fieldlink_radios_retryLogAt",-30]) >= 10) then {
  _unit setVariable ["fieldlink_radios_retryLogAt",serverTime];
  [{format ["Fieldlink radio assignment retry: unit=%1 family=%2 pending=%3 serverInventory=%4",netId _unit,_base,_assigned,_inventory]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
if (_assigned == "" && {serverTime-(_unit getVariable ["fieldlink_radios_poolNoticeAt",-30]) >= 10}) then {
 _unit setVariable ["fieldlink_radios_poolNoticeAt",serverTime];
 _notice = "Fieldlink: no unused radio identities remain for this radio type. Ask the server administrator; assignment cannot complete in this mission.";
 [{format ["Fieldlink radio assignment exhausted: unit=%1 family=%2 pool=%3",netId _unit,_base,FIELDLINK_RADIO_POOL]}] call FIELDLINK_FUNC(main,rptLog);
};
if (_assigned != "" && {_base == FIELDLINK_LR_BASE} && {!(_base in ((items _unit)+(assignedItems _unit)))}) then {
 (unitBackpack _unit) setVariable [FIELDLINK_QVAR(radios,identity),_assigned,true];
 _pending deleteAt _base;_assigned = "";
};
_unit setVariable ["fieldlink_radios_pendingAssignments",_pending];
[_assigned,_base,_notice]
