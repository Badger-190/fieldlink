#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_mode",0,[0]],["_position",[],[[]]],["_target",objNull,[objNull]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _localHost = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_localHost && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (!(_mode in [0,1,2,3])) exitWith {};
if (_mode == 0 || {isNull getAssignedCuratorLogic _unit}) exitWith {_unit setVariable [FIELDLINK_QVAR(voice,zeusReport),[]];};
if (count _position != 3 || {!(_position isEqualTypeAll 0)} || {(_position findIf {!finite _x || {abs _x > 1e6}}) >= 0}) exitWith {};
if (!isNull _target && {!alive _target || {!(_target isKindOf "CAManBase" || {_target isKindOf "LandVehicle"} || {_target isKindOf "Air"} || {_target isKindOf "Ship"})}}) then {_target = objNull;};
_unit setVariable [FIELDLINK_QVAR(voice,zeusReport),[_mode,+_position,_target,serverTime,owner _unit]];
