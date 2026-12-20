#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_base","_slot"];
// Missing equipment and unavailable controls are intentionally silent.
if (isNull player || {!alive player} || {dialog}) exitWith {false};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {false};
private _radios = ([player] call FIELDLINK_FUNC(radios,inventory)) select {
    !([_x] call FIELDLINK_FUNC(radios,isPrototype)) && {([_x] call FIELDLINK_FUNC(radios,base)) == _base} && {!isNil {FIELDLINK_VAR(radios,clientStates) get _x}}
};
if (_radios isEqualTo []) exitWith {false};
private _class = missionNamespace getVariable [[FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select (_base == FIELDLINK_LR_BASE),""];
if (!(_class in _radios)) then {_class = _radios select 0;};
["toggleCode",_class,[_slot]] call FIELDLINK_FUNC(radios,request);
true
