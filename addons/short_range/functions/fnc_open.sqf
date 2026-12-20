#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_base",FIELDLINK_RADIO_BASE]];
if (dialog) exitWith {false};
if (isNull player || {!alive player}) exitWith {false};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {true};
private _radios = ([player] call FIELDLINK_FUNC(radios,inventory)) select {([_x] call FIELDLINK_FUNC(radios,base)) == _base};
if (_radios isEqualTo []) exitWith {true};
_radios = _radios select {!([_x] call FIELDLINK_FUNC(radios,isPrototype)) && {!isNil {FIELDLINK_VAR(radios,clientStates) get _x}}};
private _key = [FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select (_base == FIELDLINK_LR_BASE);
FIELDLINK_VAR(radios,selected) = missionNamespace getVariable [_key,""];
if (!(FIELDLINK_VAR(radios,selected) in _radios)) then {FIELDLINK_VAR(radios,selected) = _radios param [0,""];};
if (FIELDLINK_VAR(radios,selected) == "" || {isNil {FIELDLINK_VAR(radios,clientStates) get FIELDLINK_VAR(radios,selected)}}) exitWith {systemChat "Fieldlink: assigning the radio. Try again in a moment."; true};
if ([player,FIELDLINK_VAR(radios,selected)] call FIELDLINK_FUNC(main,empDisabled)) exitWith {cutText ["Radio offline: EMP damage","PLAIN DOWN"];true};
missionNamespace setVariable [_key,FIELDLINK_VAR(radios,selected)];
FIELDLINK_VAR(radios,primaryPTT) = false;
FIELDLINK_VAR(radios,additionalPTT) = false;
["sync",FIELDLINK_VAR(radios,selected)] call FIELDLINK_FUNC(radios,request);
createDialog FIELDLINK_QVAR(short_range,dialog);
true
