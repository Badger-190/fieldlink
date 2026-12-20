#include "\z\fieldlink\addons\main\script_function.hpp"
// Authenticated server endpoint owns counts, coordinates, recipients and history.
params ["_unit","_action","_payload"];
private _side = side group _unit; private _uid = getPlayerUID _unit;
private _key = str _side+":"+_uid;
private _box = fieldlink_tablet_alertBoxes getOrDefault [_key,[]];
if (_action == "alertRead") exitWith {
 private _id = _payload param [0,-1,[0]];
 private _index = _box findIf {(_x select 0) == _id};
 if (_index >= 0) then {(_box select _index) set [8,true];};
};
if (_action == "alertSync") exitWith {
 private _cursor = _payload param [0,0,[0]];
 private _rows = (_box select {(_x select 0) > _cursor}) select [0,10];
 ["alerts",[_uid,str _side,_rows]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
};
if (_action != "mascal" || {!("medic" in (([_unit] call FIELDLINK_FUNC(tablet,access)) select 3))}) exitWith {};
if (serverTime-(_unit getVariable ["fieldlink_tablet_mascalAt",-60]) < 30) exitWith {["error","MASCAL already sent. Wait 30 seconds before another alert."] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
_unit setVariable ["fieldlink_tablet_mascalAt",serverTime];
private _members = [_unit] call FIELDLINK_FUNC(tablet,medicalMembers);
private _down = {alive _x && {lifeState _x == "INCAPACITATED" || {_x getVariable ["ACE_isUnconscious",false]}}} count _members;
private _dead = {!alive _x} count _members;
fieldlink_tablet_alertId = fieldlink_tablet_alertId+1;
// id, priority, time, sender, squad, [down,dead], location, type, read
private _row = [fieldlink_tablet_alertId,3,serverTime,name _unit,groupId group _unit,[_down,_dead],getPosATL _unit,"MASCAL",false];
private _recipients = allPlayers select {side group _x == _side && {([_x,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")} && {"medic" in (([_x] call FIELDLINK_FUNC(tablet,access)) select 3)}};
_recipients pushBackUnique _unit;
{
 private _dest = str _side+":"+getPlayerUID _x;
 private _history = fieldlink_tablet_alertBoxes getOrDefault [_dest,[]];
 private _copy = +_row; if (_x == _unit) then {_copy set [8,true];};
 _history pushBack _copy; if (count _history > 100) then {_history deleteAt 0;};
 fieldlink_tablet_alertBoxes set [_dest,_history];
} forEach _recipients;
["error",format ["MASCAL sent to %1 other medics. %2 down, %3 dead.",(count _recipients)-1,_down,_dead]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
