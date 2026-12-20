#include "\z\fieldlink\addons\main\script_function.hpp"
// Called after server session checks; the client cannot choose the patient group.
params ["_unit","_payload"];
if (!("medic" in (([_unit] call FIELDLINK_FUNC(tablet,access)) select 3))) exitWith {};
if (diag_tickTime-(_unit getVariable ["fieldlink_tablet_medicalAt",-10]) < 1) exitWith {};
_unit setVariable ["fieldlink_tablet_medicalAt",diag_tickTime];
private _selected = _payload param [0,"",[""]];
private _members = [_unit] call FIELDLINK_FUNC(tablet,medicalMembers);
fieldlink_tablet_medicalTicket = fieldlink_tablet_medicalTicket+1;
private _ticket = fieldlink_tablet_medicalTicket;
_unit setVariable ["fieldlink_tablet_medicalPending",[_ticket,diag_tickTime,group _unit,+_members]];
private _roster = _members apply {[netId _x,name _x,getPosATL _x,[],serverTime]};
["medicalRoster",[_ticket,groupId group _unit,_roster]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
private _owners = [];
{_owners pushBackUnique owner _x;} forEach _members;
{
 private _owner = _x;
 [_unit,_ticket,_members select {owner _x == _owner},_selected] remoteExecCall ["fieldlink_fnc_tablet_medicalCollect",_owner];
} forEach _owners;
