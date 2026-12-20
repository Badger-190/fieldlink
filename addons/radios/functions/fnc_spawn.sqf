#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]]];
if (!hasInterface || {isNull _unit} || {!local _unit} || {_unit isNotEqualTo player} || {!alive _unit}) exitWith {};
// Initial spawn and respawn only. The radio slot is index 4 of assigned gear.
if (_unit getVariable [FIELDLINK_QVAR(radios,spawnDone),false]) exitWith {};
private _old = ((getUnitLoadout _unit) param [9,[]]) param [4,""];
private _state = FIELDLINK_RADIO_DEFAULTS;
private _wasSelected = FIELDLINK_VAR(radios,selected) in ["",_old];
if (_old != "") then {
    _state = +(FIELDLINK_VAR(radios,clientStates) getOrDefault [_old,FIELDLINK_RADIO_DEFAULTS]);
    _unit unlinkItem _old;
};
_unit linkItem FIELDLINK_RADIO_BASE;
if (!(FIELDLINK_RADIO_BASE in assignedItems _unit)) exitWith {
    if (_old != "") then {_unit linkItem _old;};
    systemChat "Fieldlink: could not equip the spawn radio.";
};
_unit setVariable [FIELDLINK_QVAR(radios,spawnDone),true];
// A newly assigned identity also avoids sharing the dead body's radio ID.
[_unit,[1,[[0,0,_state,_wasSelected]]]] call FIELDLINK_FUNC(radios,restore);
