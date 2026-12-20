#include "\z\fieldlink\addons\main\script_function.hpp"
// Client channel plans. Server still authorizes every retune and scanner receiver.
params [["_mode","rows"],["_kind","SR"],["_value",0]];
private _band = parseNumber (_kind == "LR");
private _key = "fieldlink_channelPlan_"+_kind;
private _plan = +((call FIELDLINK_FUNC(main,storageNamespace)) getVariable [_key,[]]);
if !(_plan isEqualType []) then {_plan = [];};
if (_plan isEqualTo []) then {
    private _s = [FIELDLINK_RADIO_BASES select _band] call FIELDLINK_FUNC(radios,defaults);
    for "_i" from 1 to 10 do {_plan pushBack [format ["Channel %1",_i],_s select 0,_s select 3,_s select 2,_s select 1,_s select 5,_s select 4];};
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_plan];
};
private _rows = [];
{_rows pushBack [format ["local%1",_forEachIndex],_x select 0,_x select 1,_kind,_x select 2,_x select 3,_x select 4,_x select 5,_x select 6];} forEach _plan;

private _selectedKey = "fieldlink_channelSelected_"+_kind;
private _selectedId = missionNamespace getVariable ["fieldlink_channelSelectedId_"+_kind,"local0"];
private _selected = _rows findIf {(_x select 0) == _selectedId};
missionNamespace setVariable [_selectedKey,_selected];
if (_mode == "rows") exitWith {_rows};
if (_mode == "scanRows") exitWith {
    private _monitors = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelMonitors_"+_kind,[]];
    private _scan = [];
    {if ((str [_x select 1,_x select 2,_x select 4,_x select 5]) in _monitors) then {_scan pushBackUnique [_x select 2,[-1,parseNumber (_x select 4)] select (_x select 5),_band];};} forEach _rows;
    _scan
};
private _class = missionNamespace getVariable [[FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select _band,""];
private _s = +(FIELDLINK_VAR(radios,clientStates) getOrDefault [_class,[]]);
if (_mode == "status") exitWith {
    private _label = "MANUAL";
    if (_selected >= 0) then {
        private _r = _rows select _selected;
        private _matches = (_s select [0,6]) isEqualTo [_r select 2,_r select 6,_r select 5,_r select 4,_r select 8,_r select 7];
        if (_matches) then {_label = format ["CH %1: %2",_selected+1,_r select 1];} else {
            if (diag_tickTime < (missionNamespace getVariable ["fieldlink_channelPending_"+_kind,0])) then {_label = format ["SWITCHING TO CH %1: %2",_selected+1,_r select 1];};
        };
    };
    _label
};
if (_mode == "export") exitWith {
    [_plan apply {+_x},+((call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelMonitors_"+_kind,[]]),_selectedId]
};
if (_mode == "restore") exitWith {
    if !(_value isEqualType [] && {count _value == 3}) exitWith {false};
    _value params ["_saved","_monitors","_id"];
    if !(_saved isEqualType [] && {count _saved >= 1 && {count _saved <= 128}} && {_monitors isEqualType []} && {_id isEqualType ""}) exitWith {false};
    private _valid = _saved findIf {
        private _invalid = true;
        if (_x isEqualType [] && {count _x == 7} && {(_x select 1) isEqualType 0} && {(_x select 4) isEqualType 0}) then {
            private _v = [[_x select 0,[_x select 1] call FIELDLINK_FUNC(radios,formatChannel),_kind,0,_x select 2,_x select 3,[_x select 4] call FIELDLINK_FUNC(radios,formatChannel),_x select 5,_x select 6]] call FIELDLINK_FUNC(radios,presetValidate);
            _invalid = count _v != 9;
        };
        _invalid
    };
    if (_valid >= 0 || {_monitors isNotEqualTo [] && {!(_monitors isEqualTypeAll "")}}) exitWith {false};
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_saved apply {+_x}];
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_channelMonitors_"+_kind,+_monitors];
    missionNamespace setVariable ["fieldlink_channelSelectedId_"+_kind,_id];
    missionNamespace setVariable ["fieldlink_channelPending_"+_kind,0];
    call FIELDLINK_FUNC(main,storageFlush);
    [{format ["[Fieldlink radios] Personal plan restored: %1, %2 channels",_kind,count _saved]}] call FIELDLINK_FUNC(main,rptLog);
    true
};
if (_mode == "put") exitWith {
    _value params ["_index","_data"];
    if (_index < -1 || {_index >= count _plan} || {_index == -1 && {count _plan >= 128}}) exitWith {false};
    private _v = [_data] call FIELDLINK_FUNC(radios,presetValidate);
    if (count _v != 9 || {(_v select 2) != _kind}) exitWith {false};
    private _r = [_v select 0,_v select 1,_v select 4,_v select 5,_v select 6,_v select 7,_v select 8];
    private _monitors = +((call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelMonitors_"+_kind,[]]);
    if (_index < 0) then {_plan pushBack _r;} else {
        private _old = _plan select _index;
        private _oldId = str (_old select [0,4]);
        if (_oldId in _monitors) then {_monitors = _monitors - [_oldId];_monitors pushBackUnique str (_r select [0,4]);};
        _plan set [_index,_r];
    };
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_plan];
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_channelMonitors_"+_kind,_monitors];
    call FIELDLINK_FUNC(main,storageFlush);
    [{format ["[Fieldlink radios] Personal channel saved: %1 slot %2",_kind,_index]}] call FIELDLINK_FUNC(main,rptLog);
    true
};
if (_mode == "monitor") exitWith {
    if (_value < 0 || {_value >= count _rows}) exitWith {};
    private _key = "fieldlink_channelMonitors_"+_kind;
    private _monitors = +((call FIELDLINK_FUNC(main,storageNamespace)) getVariable [_key,[]]);
    private _r = _rows select _value;private _id = str [_r select 1,_r select 2,_r select 4,_r select 5];
    if (_id in _monitors) then {_monitors = _monitors - [_id];} else {_monitors pushBack _id;};
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,_monitors];call FIELDLINK_FUNC(main,storageFlush);
    fieldlink_radios_scanning = (["SR","LR"] findIf {(["scanRows",_x] call FIELDLINK_FUNC(radios,channels)) isNotEqualTo []}) >= 0;
    [{format ["[Fieldlink radios] Personal monitoring changed: %1, %2 selected",_kind,count _monitors]}] call FIELDLINK_FUNC(main,rptLog);
};
if (_mode in ["next","previous"]) then {_value = (_selected + ([1,-1] select (_mode == "previous")) + count _rows) mod count _rows;_mode = "swap";};
if (_mode == "swap") exitWith {
    if (count _s != 10 || {_value < 0} || {_value >= count _rows}) exitWith {};
    private _r = _rows select _value;
    _s set [0,_r select 2];_s set [1,_r select 6];_s set [2,_r select 5];_s set [3,_r select 4];_s set [4,_r select 8];_s set [5,_r select 7];
    missionNamespace setVariable [_selectedKey,_value];
    missionNamespace setVariable ["fieldlink_channelSelectedId_"+_kind,_r select 0];
    missionNamespace setVariable ["fieldlink_channelPending_"+_kind,diag_tickTime+5];
    missionNamespace setVariable ["fieldlink_channelExpected_"+_kind,_s select [0,6]];
    fieldlink_channelNotice = [_kind,diag_tickTime+5];
    [{format ["[Fieldlink radios] Personal channel requested: %1 slot %2",_kind,_value]}] call FIELDLINK_FUNC(main,rptLog);
    ["channel",_class,_s] call FIELDLINK_FUNC(radios,request);
};
if (_mode == "capture") exitWith {
    if (count _s != 10 || {(missionNamespace getVariable [FIELDLINK_QVAR(radios,pendingRestore),[]]) isNotEqualTo []} || {diag_tickTime < (missionNamespace getVariable ["fieldlink_channelPending_"+_kind,0])}) exitWith {};
    if (_selected >= 0) then {
        private _r = _rows select _selected;
        if ((_s select [0,6]) isNotEqualTo [_r select 2,_r select 6,_r select 5,_r select 4,_r select 8,_r select 7]) then {missionNamespace setVariable ["fieldlink_channelSelectedId_"+_kind,""];missionNamespace setVariable [_selectedKey,-1];};
    };
};
if (_mode == "gain") exitWith {
    _value params ["_slot","_change"];
    private _key = format ["fieldlink_channelGain_%1_%2",_kind,_slot];
    (call FIELDLINK_FUNC(main,storageNamespace)) setVariable [_key,(((call FIELDLINK_FUNC(main,storageNamespace)) getVariable [_key,1])+_change) max 0 min 1];call FIELDLINK_FUNC(main,storageFlush);
};
if (_mode == "ear" && {count _s == 10}) exitWith {
    _s set [7+_value,((_s select (7+_value))+1) mod 3];["channel",_class,_s] call FIELDLINK_FUNC(radios,request);
};
if (_mode == "priority") exitWith {
    private _slot = _band*2+_value;
    fieldlink_radios_prioritySlot = [_slot,-1] select ((missionNamespace getVariable ["fieldlink_radios_prioritySlot",-1]) == _slot);
};
