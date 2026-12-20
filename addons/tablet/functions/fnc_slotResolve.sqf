#include "\z\fieldlink\addons\main\script_function.hpp"
// Slot identity is server-owned and follows EntityRespawned, never a player UID or client claim.
params ["_unit"];
if (!isServer || {isNull _unit}) exitWith {[]};
private _rows = missionNamespace getVariable ["fieldlink_tablet_slots",[]];
private _i = _rows findIf {
 private _bound = _x select 5;
 private _named = missionNamespace getVariable [_x select 1 select 0,objNull];
 if (_named isEqualType objNull && {!isNull _named} && {_named != _bound} && {isNull _bound || {!alive _bound && {alive _named}} || {!isPlayer _bound && {isPlayer _named}}}) then {_bound = _named;_x set [5,_bound];};
 _bound isEqualType objNull && {_bound == _unit} && {side group _unit == (_x select 4)}
};
if (_i < 0) then {[]} else {_rows select _i}
