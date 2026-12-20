#include "\z\fieldlink\addons\main\script_function.hpp"
// One scheduled startup catch-up; later holders/stations arrive through creation events.
params [["_object",objNull,[objNull]]];
if (!isServer || {is3DEN}) exitWith {};
if (!isNull _object) exitWith {
 if (_object isKindOf "fieldlink_radio_station" || {_object isKindOf "WeaponHolder"} || {_object isKindOf "GroundWeaponHolder"} || {_object isKindOf "WeaponHolderSimulated"} || {_object isKindOf "Bag_Base"}) then {
  private _objects = missionNamespace getVariable ["fieldlink_radios_worldObjects",[]];
  _objects pushBackUnique _object;
  missionNamespace setVariable ["fieldlink_radios_worldObjects",_objects];
 };
};
if (!canSuspend) exitWith {};
private _started = diag_tickTime;
private _found = [];
{
 private _scanAt=diag_tickTime;
 _found append (allMissionObjects _x);
 [{format ["Fieldlink world startup scan: class=%1 queryMs=%2",_x,(diag_tickTime-_scanAt)*1000]}] call FIELDLINK_FUNC(main,rptLog);
 uiSleep 0.001;
} forEach ["fieldlink_radio_station","WeaponHolder","GroundWeaponHolder","WeaponHolderSimulated","Bag_Base"];
// Preserve creation events received while yielding and prune deleted objects.
private _objects = (_found + (missionNamespace getVariable ["fieldlink_radios_worldObjects",[]])) select {!isNull _x};
fieldlink_radios_worldObjects = _objects arrayIntersect _objects;
if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) then {
 [{format ["Fieldlink world discovery: objects=%1 scheduledElapsedMs=%2",count fieldlink_radios_worldObjects,(diag_tickTime-_started)*1000]}] call FIELDLINK_FUNC(main,rptLog);
};
