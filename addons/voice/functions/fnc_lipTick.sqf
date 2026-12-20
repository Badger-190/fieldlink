#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
private _reset = _this isEqualType "" && {_this == "reset"};
private _old = missionNamespace getVariable ["fieldlink_voice_lipUnits",[]];
if (_reset) exitWith {{if (!isNull _x) then {_x setRandomLip false;_x setVariable ["fieldlink_voice_lipApplied",false];};} forEach _old;fieldlink_voice_lipUnits=[];};
private _speaking = !isNull player && {alive player} && {missionNamespace getVariable [FIELDLINK_QVAR(voice,enabled),false]} && {!(missionNamespace getVariable [FIELDLINK_QVAR(voice,muted),false])} && {(FIELDLINK_EXTENSION callExtension "mouth") == "1"};
private _identity = [player,_speaking];
if (!isNull player && {isPlayer player} && {_identity isNotEqualTo (missionNamespace getVariable ["fieldlink_voice_lipLast",[]]) || {_speaking && {diag_tickTime >= (missionNamespace getVariable ["fieldlink_voice_lipNext",0])}}}) then {
 fieldlink_voice_lipLast = _identity;fieldlink_voice_lipNext = diag_tickTime+.35;
 [player,_speaking] remoteExecCall [FIELDLINK_QFUNC(voice,lipRequest),2];
};
private _units = allPlayers;
private _active = [];
{
 if (!isNull _x) then {
  private _r = _x getVariable ["fieldlink_voice_lips",[false,0,0]];
  private _on = alive _x && {isPlayer _x} && {_r select 0} && {serverTime-(_r select 1)<1} && {owner _x == (_r select 2)};
  if (_x isEqualTo player) then {_on = _speaking;};
  if (_on isNotEqualTo (_x getVariable ["fieldlink_voice_lipApplied",false])) then {_x setRandomLip _on;_x setVariable ["fieldlink_voice_lipApplied",_on];};
  if (_on) then {_active pushBack _x;};
 };
} forEach (_units + (_old - _units));
fieldlink_voice_lipUnits = _active;
