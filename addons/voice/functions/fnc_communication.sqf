#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit",["_level",-1]];
if (_level < 0) then {_level = _unit getVariable [FIELDLINK_QVAR(voice,serverLevel),FIELDLINK_VOICE_DEFAULT_LEVEL];};
private _down = lifeState _unit == "INCAPACITATED" || {_unit getVariable ["ACE_isUnconscious",false]};
if (!alive _unit) exitWith {[false,false,false,false,_level,true]};
if (!_down) exitWith {
    _unit setVariable [FIELDLINK_QVAR(voice,downSince),-1];
    [true,true,true,true,_level,false]
};
private _since = _unit getVariable [FIELDLINK_QVAR(voice,downSince),-1];
if (_since < 0) then {
    _since = serverTime;
    _unit setVariable [FIELDLINK_QVAR(voice,downSince),_since];
    _unit setVariable [FIELDLINK_QVAR(voice,downLevel),_level];
};
private _mode = FIELDLINK_VAR(voice,unconsciousMode);
private _window = serverTime - _since < FIELDLINK_VAR(voice,medicWindow);
private _saved = _unit getVariable [FIELDLINK_QVAR(voice,downLevel),_level];
private _arcade = _mode == 2;
[_mode != 0 || {_window},_arcade || {_window},_arcade,false,[_saved,3] select (!_arcade && {_window}),true]
