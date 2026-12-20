#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_slot","_pressed",["_event",[]]];
private _names = [FIELDLINK_QVAR(radios,primaryPTT),FIELDLINK_QVAR(radios,additionalPTT),FIELDLINK_QVAR(radios,longPrimaryPTT),FIELDLINK_QVAR(radios,longAdditionalPTT)];
if !(_slot in [0,1,2,3]) exitWith {false};
if ((player getVariable ["fieldlink_handset",[]]) isNotEqualTo []) then {_slot = ((player getVariable ["fieldlink_handset",[]]) select 6)*2 + (_slot mod 2);};
private _name = _names select _slot;
if (!_pressed) exitWith {
    missionNamespace setVariable [_name,false];
    uiNamespace setVariable [_name+"Input",[]];
    false
};
if (isNull player || {call FIELDLINK_FUNC(radios,pttBlocked)} || {!(( [player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 2)}) exitWith {false};
// Idempotent: ACE can forward the same key event through CBA as well.
missionNamespace setVariable [_name,true];
uiNamespace setVariable [_name+"Input",[_event param [0,displayNull],_event param [1,-1]]];
true
