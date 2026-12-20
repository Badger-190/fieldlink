#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit",["_force",false]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {false};
private _uid = getPlayerUID _unit;if (_uid == "") exitWith {false};
private _slot = [_unit] call FIELDLINK_FUNC(tablet,slotResolve);
private _claims = fieldlink_tablet_slotClaims;
private _claim = _claims getOrDefault [_uid,[]];
private _available = alive _unit && {([_unit,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")};
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if (_slot isEqualTo [] || {!_available}) exitWith {
 if (_claim isNotEqualTo []) then {
  private _old = _claim select 0;
  if ((_session param [0,objNull]) in [_unit,_old]) then {fieldlink_tablet_sessions deleteAt _uid;};
  if (!isNull _old) then {_old setVariable ["fieldlink_radios_missionPresets",[]];};
  _unit setVariable ["fieldlink_radios_missionPresets",[]];_claims deleteAt _uid;
  ["slotAssignment",[_unit,[],"",""]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
 };false
};
_slot params ["_id","_row","_group","_branch","_side","_object","_presets"];
private _role = _row select 2;private _token = _id+":"+(_row select 0);
private _blocked = [_unit,_role] call FIELDLINK_FUNC(tablet,roleOccupied);
private _expected = [_unit,_side,_role,_branch];
if (_blocked) then {_expected = [];};
private _changed = _session isNotEqualTo _expected || {_claim isEqualTo []} || {(_claim select 0) != _unit} || {(_claim param [1,""]) != _token} || {(_claim param [2,false]) isNotEqualTo _blocked};
if (_changed) then {
 if (_claim isNotEqualTo [] && {(_claim select 0) != _unit} && {!isNull (_claim select 0)}) then {(_claim select 0) setVariable ["fieldlink_radios_missionPresets",[]];};
 if (_blocked) then {fieldlink_tablet_sessions deleteAt _uid;} else {fieldlink_tablet_sessions set [_uid,_expected];};
 _unit setVariable ["fieldlink_radios_missionPresets",[+_presets,[]] select _blocked];
 _unit setVariable ["fieldlink_tablet_allUnits",false];
 _claims set [_uid,[_unit,_token,_blocked]];
 [{format ["Fieldlink Squad Manager: slot %1 provisioned; role=%2 branch=%3 occupied=%4",_token,_role,_branch,_blocked]}] call FIELDLINK_FUNC(main,rptLog);
};
if (_changed || {_force}) then {
 private _access = if (_blocked) then {[]} else {[_unit] call FIELDLINK_FUNC(tablet,access)};
 ["slotAssignment",[_unit,_access,_token,["","Configured role is occupied. Waiting for a free role slot."] select _blocked]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
 if (_changed && {!_blocked}) then {["color",_unit,group _unit,_row select 3,-1] remoteExecCall ["fieldlink_fnc_tablet_squadLocal",owner _unit];};
};
true
