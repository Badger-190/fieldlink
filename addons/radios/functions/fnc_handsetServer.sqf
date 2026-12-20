#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_mode","",[""]],["_key","",[""]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _host = !isRemoteExecuted && {hasInterface} && {_unit == player} && {local _unit};
if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
private _bind = {
 params ["_peer"];
 private _sr = fieldlink_radios_world getOrDefault [_unit getVariable ["fieldlink_radios_shortActive",""],[]];
 private _lr = fieldlink_radios_world getOrDefault [_unit getVariable ["fieldlink_radios_longActive",""],[]];
 FIELDLINK_EXTENSION callExtension format ["field_bind %1 %2 %3 %4",owner _unit,(_sr param [4,0]) toFixed 0,(_lr param [4,0]) toFixed 0,_peer toFixed 0];
};
if (_mode == "release") exitWith {_unit setVariable ["fieldlink_handset",[],true];[0] call _bind;};
if (_mode != "take" || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious",false]} || {lifeState _unit == "INCAPACITATED"} || {!isNull objectParent _unit}) exitWith {};
private _record = fieldlink_radios_world getOrDefault [_key,[]];
if (_record isEqualTo [] && {(_key select [0,7]) == "placed:"}) then {
 private _station = objectFromNetId (_key select [7]);
 if (!isNull _station && {_unit distance _station <= 3} && {[_station] call FIELDLINK_FUNC(radios,worldRegister)}) then {
  call FIELDLINK_FUNC(radios,worldTick);
  _record = fieldlink_radios_world getOrDefault [_key,[]];
 };
};
if (_record isEqualTo []) exitWith {};
_record params ["_object","_class","_state","_scan","_peer","_band"];
if (isNull _object || {_object == _unit} || {_unit distance _object > 3} || {_object isKindOf "CAManBase" && {alive _object} && {_band != 1}}) exitWith {};
if ((allPlayers findIf {_x != _unit && {((_x getVariable ["fieldlink_handset",[]]) param [0,""]) == _key}}) >= 0) exitWith {};
_unit setVariable ["fieldlink_handset",[_key,_object,_class,+_state,+_scan,_peer,_band],true];
[_peer] call _bind;
[{format ["Fieldlink handset connected: %1 to %2",netId _unit,_key]}] call FIELDLINK_FUNC(main,rptLog);
