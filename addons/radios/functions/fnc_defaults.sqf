#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_class",["_saved",[]]];
private _maximum = [_class] call FIELDLINK_FUNC(radios,maxChannel);
private _minimum = [FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
private _defaults = [FIELDLINK_RADIO_DEFAULTS,FIELDLINK_LR_DEFAULTS] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
if (!(count _saved in [7,10])) exitWith {+_defaults};
private _result = +_saved;
if (count _result == 7) then {_result append [0,0,false];};
if (!((_result select 7) in [0,1,2])) then {_result set [7,0];};
if (!((_result select 8) in [0,1,2])) then {_result set [8,0];};
if (!((_result select 9) isEqualType true)) then {_result set [9,false];};
// Older saved long-range channels outside the new band fall back per slot.
for "_i" from 0 to 1 do {
    private _channel = _result select _i;
    if (!(_channel isEqualType 0) || {_channel < _minimum} || {_channel > _maximum} || {_channel != floor _channel}) then {_result set [_i,_defaults select _i];};
};
_result
