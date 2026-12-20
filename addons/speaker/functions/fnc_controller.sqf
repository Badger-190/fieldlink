#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
if (isNull _object) exitWith {objNull};
private _vehicle = !(_object isKindOf "fieldlink_speaker_charge6");
private _humans = if (_vehicle) then {crew _object select {isPlayer _x && {alive _x} && {!(_x getVariable ["ACE_isUnconscious",false])}}} else {[]};
private _wearer = attachedTo _object;
if (!(_wearer isKindOf "CAManBase") || {!alive _wearer}) then {_wearer=objNull;};
private _holder = _object getVariable ["fieldlink_speaker_controller",objNull];
private _valid = !isNull _holder && {alive _holder} && {_holder in allPlayers} && {_holder distance _object <= 5} && {serverTime <= (_object getVariable ["fieldlink_speaker_controlUntil",0])};
[_vehicle,_humans,driver _object,_object getVariable ["fieldlink_speaker_aux",objNull],_object getVariable ["fieldlink_speaker_auxDriver",objNull],_wearer,_holder,_valid,objNull] call FIELDLINK_FUNC(speaker,controlPolicy)
