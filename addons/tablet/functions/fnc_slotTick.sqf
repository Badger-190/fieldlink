#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
// Expire claims before assigning role-limited slots to new occupants.
{
 private _uid = _x;private _claim = fieldlink_tablet_slotClaims get _uid;private _u = _claim select 0;
 if (isNull _u || {!isPlayer _u} || {!alive _u} || {getPlayerUID _u != _uid} || {([_u,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")}) then {
  if (((fieldlink_tablet_sessions getOrDefault [_uid,[]]) param [0,objNull]) == _u) then {fieldlink_tablet_sessions deleteAt _uid;};
  if (!isNull _u) then {_u setVariable ["fieldlink_radios_missionPresets",[]];};
  fieldlink_tablet_slotClaims deleteAt _uid;
 };
} forEach keys fieldlink_tablet_slotClaims;
{[_x] call FIELDLINK_FUNC(tablet,slotProvision);} forEach allPlayers;
