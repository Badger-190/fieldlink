#include "..\script_component.hpp"
if (!hasInterface || {isRemoteExecuted && {remoteExecutedOwner != 2}} || {!isRemoteExecuted && {!isServer}}) exitWith {};
params ["_assigned","_states",["_base",FIELDLINK_RADIO_BASE],["_notice",""],["_presets",[0,[]]],["_presetRadio",""]];
// An allocation requested before opening Arsenal can arrive after it opens.
// Leave the base item intact; normal allocation retries after Arsenal closes.
if (_assigned != "" && {!(call FIELDLINK_FUNC(radios,arsenalActive))} && {_base in ((items player) + (assignedItems player))}) then {
    if (_base in assignedItems player) then {
        player unlinkItem _base;
        player linkItem _assigned;
    } else {
        private _container = if (_base in uniformItems player) then {0} else {[2,1] select (_base in vestItems player)};
        player removeItem _base;
        switch (_container) do {
            case 0: {player addItemToUniform _assigned;};
            case 1: {player addItemToVest _assigned;};
            case 2: {player addItemToBackpack _assigned;};
        };
    };
    if (!(_assigned in ([player] call FIELDLINK_FUNC(radios,inventory)))) then {
        player addItem _base;
        systemChat "Fieldlink: radio assignment could not fit in inventory. Free a slot and retry.";
    };
};
fieldlink_radios_presetClient = _presets;
FIELDLINK_VAR(radios,clientStates) = createHashMapFromArray _states;
// Acknowledge retunes before capturing the active personal slot. A delayed old
// response must not overwrite a newly selected channel's stored frequencies.
if (_presetRadio != "") then {
    private _kind = ["SR","LR"] select (([_presetRadio] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE);
    private _s = FIELDLINK_VAR(radios,clientStates) getOrDefault [_presetRadio,[]];
    if (count _s == 10 && {(_s select [0,6]) isEqualTo (missionNamespace getVariable ["fieldlink_channelExpected_"+_kind,[]])}) then {missionNamespace setVariable ["fieldlink_channelPending_"+_kind,0];};
};
if (_notice != "") then {systemChat _notice;};

// Refresh shared vehicle settings when another occupant retunes the mounted radio.
disableSerialization;
private _display = findDisplay FIELDLINK_RADIO_IDD;
if (!isNull _display && {(FIELDLINK_VAR(radios,selected) find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0}) then {
    private _state = FIELDLINK_VAR(radios,clientStates) getOrDefault [FIELDLINK_VAR(radios,selected),[]];
    if (count _state == 10) then {
        _display setVariable [FIELDLINK_QVAR(short_range,state),+_state];
        [false,_display] call FIELDLINK_FUNC(short_range,render);
    };
};

if (!isNull _display && {_presetRadio != ""} && {_presetRadio == FIELDLINK_VAR(radios,selected)}) then {
    _display setVariable ["presetPending",false];
    private _s = FIELDLINK_VAR(radios,clientStates) getOrDefault [_presetRadio,[]];
    if (count _s == 10) then {
        _display setVariable [FIELDLINK_QVAR(short_range,state),+_s];
        _display setVariable [FIELDLINK_QVAR(short_range,codeMode),false];
        [true,_display] call FIELDLINK_FUNC(short_range,render);
    };
};
