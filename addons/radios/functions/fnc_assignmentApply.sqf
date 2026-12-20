#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_assigned","_base"];
private _completed = missionNamespace getVariable ["fieldlink_radios_completedAssignments",createHashMap];
private _inventory=[player] call FIELDLINK_FUNC(radios,inventory);
if (_assigned in _inventory) exitWith {
 _completed set [_assigned,true];missionNamespace setVariable ["fieldlink_radios_completedAssignments",_completed];
 ["allocateAck",_assigned] call FIELDLINK_FUNC(radios,request);
};
// Do not recreate a dropped identity. Retire its stuck reservation so a current
// prototype can receive a new identity, rather than acknowledging it forever.
if (_assigned in _completed) exitWith {
 ["allocateRetired",_assigned] call FIELDLINK_FUNC(radios,request);
};
private _arsenal=call FIELDLINK_FUNC(radios,arsenalActive);
private _hasBase=_base in ((items player)+(assignedItems player));
if (_arsenal || {!_hasBase}) then {
 if (diag_tickTime-(missionNamespace getVariable ["fieldlink_radios_assignmentSkipAt",-30])>=10) then {
  missionNamespace setVariable ["fieldlink_radios_assignmentSkipAt",diag_tickTime];
  [{format ["Fieldlink radio assignment deferred: identity=%1 base=%2 arsenal=%3 hasBase=%4 inventory=%5",_assigned,_base,_arsenal,_hasBase,_inventory]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
// Arsenal owns equipment while open; the same reservation will be retried later.
if (_assigned != "" && {!_arsenal} && {_hasBase}) then {
 private _location = if (_base in assignedItems player) then {3} else {if (_base in uniformItems player) then {0} else {[2,1] select (_base in vestItems player)}};
 private _before = {_x == _base} count (items player + assignedItems player);
 if (_location == 3) then {player unlinkItem _base;} else {player removeItem _base;};
 private _removed = ({_x == _base} count (items player + assignedItems player)) < _before;
 if (_removed) then {
  switch (_location) do {
   case 0: {player addItemToUniform _assigned;};
   case 1: {player addItemToVest _assigned;};
   case 2: {player addItemToBackpack _assigned;};
   case 3: {player linkItem _assigned;};
  };
 };
 private _success = _assigned in ([player] call FIELDLINK_FUNC(radios,inventory));
 if (_success) then {
  _completed set [_assigned,true];missionNamespace setVariable ["fieldlink_radios_completedAssignments",_completed];
  ["allocateAck",_assigned] call FIELDLINK_FUNC(radios,request);
 } else {
  if (_removed) then {
   switch (_location) do {
    case 0: {player addItemToUniform _base;};
    case 1: {player addItemToVest _base;};
    case 2: {player addItemToBackpack _base;};
    case 3: {player linkItem _base;};
   };
  };
  if (diag_tickTime-(missionNamespace getVariable ["fieldlink_radios_assignmentNoticeAt",-30]) >= 10) then {
   missionNamespace setVariable ["fieldlink_radios_assignmentNoticeAt",diag_tickTime];
   systemChat "Fieldlink: radio replacement failed. Check inventory space or mission equipment restrictions; the same assignment will retry.";
  };
 };
 [{format ["Fieldlink radio assignment result: identity=%1 base=%2 removed=%3 success=%4 location=%5 clientInventory=%6",_assigned,_base,_removed,_success,_location,[player] call FIELDLINK_FUNC(radios,inventory)]}] call FIELDLINK_FUNC(main,rptLog);
};
