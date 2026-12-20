#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only atomic ownership handoff. Decoder retarget preserves the current track cursor.
params ["_from","_to"];
if (!isServer || {isNull _from} || {isNull _to}) exitWith {false};
private _source = _from getVariable ["fieldlink_speaker_source",objNull];
if (isNull _source) exitWith {false};
{
 private _key = "fieldlink_speaker_"+_x;
 if !(isNil {_from getVariable _key}) then {_to setVariable [_key,_from getVariable _key,true];} else {_to setVariable [_key,nil,true];};
} forEach ["source","sourceOwner","sourceUid","playing","finished","tracks","indices","playlist","track","epoch","volume","eq","shuffle","loop","order","cursor","elapsed","duration","seek","seekSerial"];
_from setVariable ["fieldlink_speaker_resumePlaying",_from getVariable ["fieldlink_speaker_playing",false]];
_from setVariable ["fieldlink_speaker_playing",false,true];
_from setVariable ["fieldlink_speaker_source",objNull,true];
_source setVariable ["fieldlink_speaker_handoff",[_from getVariable ["fieldlink_speaker_id",0],_to getVariable ["fieldlink_speaker_id",0],serverTime],true];
true
