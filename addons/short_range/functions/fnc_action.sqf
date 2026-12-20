#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_action",["_button",0]];
private _display = findDisplay FIELDLINK_RADIO_IDD;
if (isNull _display || {_display getVariable ["presetPending",false]}) exitWith {};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {closeDialog 0;};
private _class = FIELDLINK_VAR(radios,selected);
if (!(_class in ([player] call FIELDLINK_FUNC(radios,inventory)))) exitWith {closeDialog 0;};
if (([_class] call FIELDLINK_FUNC(radios,base)) != (_display getVariable FIELDLINK_QVAR(radios,panelBase))) exitWith {closeDialog 0;};
private _maximum = [_class] call FIELDLINK_FUNC(radios,maxChannel);
private _minimum = [FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
private _s = +(_display getVariable FIELDLINK_QVAR(short_range,state));
private _slot = _display getVariable FIELDLINK_QVAR(short_range,slot);
private _code = _display getVariable FIELDLINK_QVAR(short_range,codeMode);
private _edit = _display displayCtrl FIELDLINK_RADIO_EDIT;
private _save = false;
private _reset = false;
switch (_action) do {
    case "normalize": {
        private _text = ctrlText _edit;
        private _clean = [_text,_code] call FIELDLINK_FUNC(radios,input);
        if (_text != _clean) then {_edit ctrlSetText _clean;};
    };
    case "primary";
    case "additional": {
        _display setVariable [FIELDLINK_QVAR(short_range,slot),parseNumber (_action == "additional")];
        FIELDLINK_VAR(radios,debugSlot) = 1 + parseNumber (_action == "additional");
        _display setVariable [FIELDLINK_QVAR(short_range,codeMode),false];
        _reset = true;
    };
    case "code": {
        if (_button == 1) then {
            private _index = [2,4] select _slot;
            _s set [_index,!(_s select _index)]; _save = true;
        } else {
            _display setVariable [FIELDLINK_QVAR(short_range,codeMode),!_code]; _reset = true;
        };
    };
    case "protect": {private _index = [2,4] select _slot; _s set [_index,!(_s select _index)]; _save = true;};
    case "ear": {_s set [7+_slot,((_s select (7+_slot))+1) mod 3];_save = true;};
    case "speaker": {_s set [9,!(_s select 9)];_save = true;};
    case "clear": {_edit ctrlSetText "";};
    case "volume": {_s set [6,(((_s select 6) + ([-1,1] select (_button == 1))) max 0) min 10]; _save = true;};
    case "up";
    case "down": {
        if (!_code) then {
            private _value = [ctrlText _edit,_maximum] call FIELDLINK_FUNC(radios,channel);
            _value = ((_value + ([1,-1] select (_action == "down"))) max _minimum) min _maximum;
            _edit ctrlSetText ([_value] call FIELDLINK_FUNC(radios,formatChannel));
        };
    };
    case "radio": {
        private _radios = ([player] call FIELDLINK_FUNC(radios,inventory)) arrayIntersect ([player] call FIELDLINK_FUNC(radios,inventory));
        _radios = _radios select {([_x] call FIELDLINK_FUNC(radios,base)) == (_display getVariable FIELDLINK_QVAR(radios,panelBase)) && {!([_x] call FIELDLINK_FUNC(radios,isPrototype))} && {!isNil {FIELDLINK_VAR(radios,clientStates) get _x}}};
        if (_radios isNotEqualTo []) then {
            private _index = ((_radios find _class) + ([-1,1] select (_button == 1)) + count _radios) mod count _radios;
            _class = _radios select _index; FIELDLINK_VAR(radios,selected) = _class;
            missionNamespace setVariable [[FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select (_maximum == FIELDLINK_LR_MAX_CHANNEL),_class];
            _s = +(FIELDLINK_VAR(radios,clientStates) get _class);
            ["sync",_class] call FIELDLINK_FUNC(radios,request);
            _reset = true;
        };
    };
    case "enter": {
        private _text = [ctrlText _edit,_code] call FIELDLINK_FUNC(radios,input);
        _edit ctrlSetText _text;
        if (_code) then {
            if (count _text == 4 && {((toArray _text) findIf {_x < 48 || {_x > 57}}) < 0}) then {_s set [[3,5] select _slot,_text]; _save = true;} else {systemChat "Fieldlink: enter exactly four digits, including leading zeros.";};
        } else {
            private _value = [_text,_maximum] call FIELDLINK_FUNC(radios,channel);
            if (_value >= _minimum) then {_s set [_slot,_value]; _save = true; _reset = true;} else {systemChat format ["Fieldlink: channel must be %2 to %1 in steps of 0.1.",[_maximum] call FIELDLINK_FUNC(radios,formatChannel),[_minimum] call FIELDLINK_FUNC(radios,formatChannel)];};
        };
    };
    default {
        private _text = ctrlText _edit;
        _edit ctrlSetText ([_text + _action,_code] call FIELDLINK_FUNC(radios,input));
    };
};
if (_action == "radio" && {_class != (_display getVariable ["fieldlink_uiItem",""])}) exitWith {
 private _band = [_class] call FIELDLINK_FUNC(radios,base);closeDialog 0;
 [{[_this] call FIELDLINK_FUNC(short_range,open);},_band] call CBA_fnc_execNextFrame;
};
_display setVariable [FIELDLINK_QVAR(short_range,state),_s];
if (_save) then {
    FIELDLINK_VAR(radios,clientStates) set [_class,+_s];
    ["save",_class,_s] call FIELDLINK_FUNC(radios,request);
};
[_reset] call FIELDLINK_FUNC(short_range,render);
