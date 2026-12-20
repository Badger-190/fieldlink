#include "\z\fieldlink\addons\main\script_function.hpp"
// Server keeps casualties associated with their squad until respawn/cleanup.
params ["_viewer"];
private _group = group _viewer;
private _members = units _group;
private _livingUIDs = (_members select {alive _x}) apply {getPlayerUID _x};
_members = _members select {private _uid = _x getVariable ["fieldlink_tablet_casualtyUID",getPlayerUID _x]; alive _x || {_uid == "" || {!(_uid in _livingUIDs)}}};
{
 private _uid = _x getVariable ["fieldlink_tablet_casualtyUID",""];
 if ((group _x == _group || {(_x getVariable ["fieldlink_tablet_casualtyGroup",grpNull]) == _group}) && {_uid == "" || {!(_uid in _livingUIDs)}}) then {_members pushBackUnique _x;};
} forEach allDeadMen;
_members select [0,32]
