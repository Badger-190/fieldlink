#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-owned capability resolution. Saved profiles never participate.
params ["_unit",["_overrideRole",""],["_overrideBranch",""]];
private _uid = getPlayerUID _unit;
private _session = fieldlink_tablet_sessions getOrDefault [_uid,[]];
private _role = _session param [2,"Infantryman"];
private _branch = _session param [3,"Infantry"];
if (_overrideRole != "") then {_role = _overrideRole; _branch = _overrideBranch;};
private _assignment = [];
private _ownerUID = "";
private _leaders = ["Battlefield Commander","Platoon Leader","Squad Leader"];
private _nativeLeader = _role == "Battlefield Commander" || {_role in _leaders && {_branch == "Infantry"}};
if (_nativeLeader) then {
 _ownerUID = _uid;
} else {
 private _group = group _unit;
 private _candidate = _group getVariable ["fieldlink_tablet_squadOwner",""];
 private _leaderSession = fieldlink_tablet_sessions getOrDefault [_candidate,[]];
 private _entry = fieldlink_tablet_squads getOrDefault [_candidate,[]];
 private _expandedLeader = count _entry >= 6 && {missionNamespace getVariable ["fieldlink_tablet_unassignedBft",false]} && {(_entry select 3) == "Squad Leader"} && {(_entry select 5) == (_leaderSession param [2,""])};
 if (count _entry >= 5 && {count _leaderSession >= 4} && {(_entry select 0) == _group} && {(_entry param [5,_entry select 3]) == (_leaderSession select 2)} && {(_entry select 4) == side group _unit} && {(_leaderSession select 1) == side group _unit} && {(_leaderSession select 2) == "Battlefield Commander" || {(_leaderSession select 3) == "Infantry" && {(_leaderSession select 2) in _leaders}} || {_expandedLeader}} && {group (_leaderSession select 0) == _group}) then {
  private _slot = []; private _teamLead = false;
  {{if ((_x select 0) == _uid) then {_slot = _x; _teamLead = _forEachIndex == 0;};} forEach _x;} forEach (_entry select 1 select 2);
  if (_slot isNotEqualTo []) then {
   _ownerUID = _candidate;
   private _supportDuty = if ((_leaderSession select 3) == "Infantry" && {(_leaderSession select 2) != "Battlefield Commander"}) then {""} else {_slot param [4,""]};
   _assignment = [_entry select 3,_slot select 2,_slot select 3,_teamLead,_supportDuty];
  };
 };
};
private _missionSlot = [_unit] call FIELDLINK_FUNC(tablet,slotResolve);
if (_missionSlot isNotEqualTo [] && {!_nativeLeader}) then {
 private _row = _missionSlot select 1;private _leaderSlot = [leader group _unit] call FIELDLINK_FUNC(tablet,slotResolve);
 private _leaderRole = if (_leaderSlot isEqualTo []) then {"Squad Leader"} else {_leaderSlot select 1 select 2};
 _assignment = [_leaderRole,_row select 4,_row select 5,_row select 6,_row select 7];
 _ownerUID = getPlayerUID leader group _unit;
};
private _ownEntry = fieldlink_tablet_squads getOrDefault [_uid,[]];
private _hasTeam = count _ownEntry >= 5 && {(_ownEntry select 0) == group _unit} && {(_ownEntry select 1 select 2) findIf {(_x findIf {(_x select 0) != ""}) >= 0} >= 0};
private _armor = _branch == "Armor" && {_role in ["Vehicle Commander","Crewman","Platoon Leader"]};
private _armorCtx = if (_armor) then {[_unit,_role] call FIELDLINK_FUNC(tablet,armorContext)} else {["",[],"",[]]};
private _armorAssigned = (_armorCtx select 1) isNotEqualTo [] || {(_armorCtx select 3) isNotEqualTo []};
private _air = _branch == "Air" && {_role in ["Pilot","Flight Commander","Squadron Commander"]};
private _airCtx = if (_air) then {[_unit,_role] call FIELDLINK_FUNC(tablet,airContext)} else {["",[],"",[]]};
private _airAssigned = (_airCtx select 1) isNotEqualTo [] || {(_airCtx select 3) isNotEqualTo []};
private _expanded = !_airAssigned && !_armorAssigned && (missionNamespace getVariable ["fieldlink_tablet_unassignedBft",false]) && {_assignment isEqualTo []} && {!_hasTeam};
private _policy = [_role,_branch,_assignment,_expanded] call fieldlink_fnc_tablet_capabilities;
if (_hasTeam && {missionNamespace getVariable ["fieldlink_tablet_unassignedBft",false]} && {(_ownEntry param [5,""]) == _role} && {!_nativeLeader}) then {
 (_policy select 1) pushBackUnique "squad"; (_policy select 1) pushBackUnique "squadManager";
 _policy set [0,"Squad Leader"];
};
if (_armor) then {
 private _p = (_policy select 1) - ["mysquad","squad","squadManager"];
 if (_role != "Platoon Leader") then {_p pushBackUnique "mycrew";};
 if (_role == "Vehicle Commander") then {_p pushBackUnique "crew";};
 if (_role == "Platoon Leader") then {_p pushBackUnique "platoon";};
 if (_armorAssigned || {_assignment isEqualTo []}) then {_policy set [0,"Armor"]; _ownerUID = _armorCtx select 0;};
 if ((_armorCtx select 1) isNotEqualTo [] && {(_armorCtx select 1 select 2 select 1) == "Artillery"}) then {_p pushBackUnique "artillery";};
 _policy set [1,_p];
};
if (_air) then {
 private _p = (_policy select 1)-["mysquad","squad","squadManager"];
 _p pushBackUnique "myflight";
 if (_role == "Flight Commander") then {_p pushBackUnique "flight";};
 if (_role == "Squadron Commander") then {_p pushBackUnique "squadron";};
 if (_airAssigned || {_assignment isEqualTo []}) then {_policy set [0,"Air"]; _ownerUID = _airCtx select 0;};
 _policy set [1,_p];
};
if ("squad" in (_policy select 1) || {"crew" in (_policy select 1)}) then {(_policy select 1) pushBackUnique "teamservices";};
if ([_unit] call FIELDLINK_FUNC(tablet,engineerEligible)) then {(_policy select 1) pushBackUnique "engineer";};
private _supportKey = str side group _unit+":"+_uid;
private _specialty = (missionNamespace getVariable ["fieldlink_tablet_specialties",createHashMap]) getOrDefault [_supportKey,""];
private _types = [_policy select 1,missionNamespace getVariable ["fieldlink_tablet_supportSplit",false],_specialty,missionNamespace getVariable ["fieldlink_tablet_medicMedevac",true]] call FIELDLINK_FUNC(tablet,supportTypes);
if ("rto" in (_policy select 1) || {_types isNotEqualTo []} || {"artillery" in (_policy select 1)} || {"logistics" in (_policy select 1)} || {_air}) then {(_policy select 1) pushBackUnique "support";};
if ("CAS" in _types) then {(_policy select 1) pushBackUnique "jtac";};
if ("Artillery Fire Mission" in _types) then {(_policy select 1) pushBackUnique "fo";};
[_role,_branch,_policy select 0,_policy select 1,_ownerUID]
