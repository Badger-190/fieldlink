#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isRemoteExecuted && {remoteExecutedOwner != 2}} || {!isRemoteExecuted && {!isServer}}) exitWith {};
params ["_directory","_call","_number","_peer",["_notice",""],["_missed",[]]];
if (_notice != "") then {systemChat _notice;};
private _old = FIELDLINK_VAR(phone,call);
FIELDLINK_VAR(phone,directory) = _directory;
FIELDLINK_VAR(phone,call) = _call;
FIELDLINK_VAR(phone,number) = _number; FIELDLINK_VAR(phone,missedCalls) = _missed;
FIELDLINK_VAR(phone,peer) = _peer;
FIELDLINK_VAR(phone,lastServer) = diag_tickTime;
if (_call isNotEqualTo [] && {_old isEqualTo [] || {(_old select 3) != (_call select 3)}}) then {FIELDLINK_VAR(phone,suppressedCall) = -1;};
["tick"] call FIELDLINK_FUNC(phone,audio);
if (_call isNotEqualTo [] && {(_call select 0) == "ring"}) then {
    FIELDLINK_VAR(phone,paused) = true; ["previewStop"] call FIELDLINK_FUNC(phone,audio);
    if (_old isEqualTo [] || {(_old select 0) != "ring"}) then {systemChat "Fieldlink: incoming phone call. Open your phone to accept or decline.";};
};
if (_old isNotEqualTo [] && {_call isEqualTo []}) then {systemChat "Fieldlink: call ended.";};
if (!isNull findDisplay FIELDLINK_PHONE_IDD) then {[] call FIELDLINK_FUNC(phone,render);};
