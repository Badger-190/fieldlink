#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only by the server hearing handler or its validated owner-side receiver.
params ["_listener", "_speaker", "_heardPosition"];
if (!local _listener || {!alive _listener} || {count _heardPosition != 3}) exitWith {};
private _group = group _listener;
if ((units _group findIf {isPlayer _x}) >= 0) exitWith {};
if (((side _group) getFriend (side group _speaker)) >= 0.6) exitWith {};
if (!isNull objectParent _listener || {behaviour _listener in ["COMBAT", "STEALTH"]} || {!(_listener checkAIFeature "PATH")} || {!(_listener checkAIFeature "MOVE")} || {captive _listener}) exitWith {};
if (serverTime < (_group getVariable [FIELDLINK_QVAR(voice,nextInvestigation), 0])) exitWith {};
_group setVariable [FIELDLINK_QVAR(voice,nextInvestigation), serverTime + FIELDLINK_VOICE_INVESTIGATE_COOLDOWN, true];
private _origin = getPosATL _listener;
private _waypoint = currentWaypoint _group;
_listener doWatch _heardPosition;
_listener doMove _heardPosition;
// One listener investigates a snapshot, not a continuously tracked player.
// Existing waypoints are neither removed nor rewritten.
[{
    params ["_listener", "_group", "_origin", "_waypoint", "_heardPosition"];
    if (isNull _listener || {!local _listener} || {!alive _listener}) exitWith {};
    _listener doWatch objNull;
    if (group _listener != _group || {(units _group findIf {isPlayer _x}) >= 0} || {behaviour _listener == "COMBAT"} || {currentWaypoint _group != _waypoint}) exitWith {};
    if (!isNull objectParent _listener) exitWith {};
    private _destination = expectedDestination _listener;
    if (!unitReady _listener && {(_destination select 0) distance _heardPosition > 3}) exitWith {};
    if (_listener != leader _group) then {
        _listener doFollow leader _group;
    } else {
        private _returnPosition = if (_waypoint < count waypoints _group) then {waypointPosition [_group, _waypoint]} else {_origin};
        _listener doMove _returnPosition;
    };
}, [_listener, _group, _origin, _waypoint, +_heardPosition], FIELDLINK_VOICE_INVESTIGATE_TIME] call CBA_fnc_waitAndExecute;

