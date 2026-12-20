#include "\z\fieldlink\addons\main\script_function.hpp"
// Duty authority is derived from current server rosters, never client services.
params ["_unit"];
private _uid = getPlayerUID _unit; private _side = side group _unit;
private _grant = fieldlink_tablet_engineerDuties getOrDefault [_uid,[]];
private _valid = false;
if (_grant isNotEqualTo [] && {(_grant select 0) == _side}) then {
 private _ownerUID = _grant select 1;
 private _roster = fieldlink_tablet_squads getOrDefault [_ownerUID,[]];
 private _session = fieldlink_tablet_sessions getOrDefault [_ownerUID,[]];
 if ((_session param [2,""]) in ["Battlefield Commander","Platoon Leader"] && {count _roster >= 6} && {(_roster select 4) == _side} && {(_roster select 0) == group _unit} && {_session isEqualTo [] || {(_session select 2) == (_roster select 5)}}) then {
  _valid = _uid == _ownerUID || {((_roster select 1 select 2) findIf {(_x findIf {(_x select 0) == _uid}) >= 0}) >= 0};
 };
};
if (_valid) exitWith {true};
private _s = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_s param [3,""]) != "Armor" || {!((_s param [2,""]) in ["Vehicle Commander","Crewman"])}) exitWith {false};
private _ctx = [_unit] call FIELDLINK_FUNC(tablet,armorContext);
private _record = _ctx select 1;
_record isNotEqualTo [] && {fieldlink_tablet_engineerCrews getOrDefault [_ctx select 0,false]}
