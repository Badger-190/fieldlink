#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_connected",true,[true]],["_all",false,[true]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _localHost = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_localHost && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
private _vehicle = ([_unit] call FIELDLINK_FUNC(voice,infantryPhoneProfile)) select 0;
private _policy = [_unit,1] call FIELDLINK_FUNC(voice,communication);
if (isNull _vehicle || {!alive _unit} || {!(_policy select 3)}) then {_connected=false;_all=false;};
private _old = _unit getVariable ["fieldlink_intercomReport",[]];
_unit setVariable ["fieldlink_intercomReport",[_vehicle,_connected,_all,serverTime,owner _unit],true];
if (count _old != 5 || {(_old select [0,3]) isNotEqualTo [_vehicle,_connected,_all]}) then {
 [{format ["Fieldlink intercom: %1 connected=%2 all=%3",netId _unit,_connected,_all]}] call FIELDLINK_FUNC(main,rptLog);
};
