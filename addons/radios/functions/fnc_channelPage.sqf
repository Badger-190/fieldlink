#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d","_kind","_make","_page","_rows","_tab"];
if (_tab == "edit") exitWith {
    private _index = _d getVariable ["channelEditIndex",-1];
    private _row = if (_index >= 0 && {_index < count _rows}) then {_rows select _index} else {["",format ["Channel %1",count _rows+1],[1110,300] select (_kind == "LR"),_kind,"0000",false,[1111,301] select (_kind == "LR"),"0000",false]};
    private _fields = [];
    {
        _x params ["_label","_value"];
        private _y = .325+_forEachIndex*.074;
        ["RscText",_label,.205,_y,.59,.025,.017] call _make;
        _fields pushBack (["RscEdit",_value,.205,_y+.026,.59,.042,.022] call _make);
    } forEach [["CHANNEL NAME",_row select 1],["PRI MHz",[_row select 2] call FIELDLINK_FUNC(radios,formatChannel)],["ADD MHz",[_row select 6] call FIELDLINK_FUNC(radios,formatChannel)],["PRI CODE (blank = off)",["",_row select 4] select (_row select 5)],["ADD CODE (blank = off)",["",_row select 7] select (_row select 8)]];
    _d setVariable ["channelFields",_fields];
    _d setVariable ["channelEditError",["RscText","",.205,.70,.59,.04,.014] call _make];
    {
        _x params ["_label","_mode","_left"];
        private _b = ["fieldlink_radios_programmerButton",_label,_left,.76,.285,.045,.02] call _make;
        _b setVariable ["mode",_mode];
        _b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;[_c getVariable "mode",ctrlParent _c] call FIELDLINK_FUNC(radios,programmer);}];
    } forEach [["SAVE CHANNEL","editSave",.205],["CANCEL","channels",.51]];
};
if (_tab == "audio") exitWith {
    private _class = FIELDLINK_VAR(radios,selected);
    private _s = FIELDLINK_VAR(radios,clientStates) getOrDefault [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];
    for "_slot" from 0 to 1 do {
        private _y = .34+_slot*.18;
        private _gain = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable [format ["fieldlink_channelGain_%1_%2",_kind,_slot],1];
        ["RscText",format ["%1 VOLUME: %2",["PRI","ADD"] select _slot,round (_gain*100)],.205,_y,.59,.04,.021] call _make;
        {
            _x params ["_text","_mode","_value","_left","_width"];
            private _b = ["fieldlink_radios_programmerButton",_text,_left,_y+.045,_width,.04,.019] call _make;
            _b setVariable ["command",[_mode,_kind,_value]];
            _b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;private _d = ctrlParent _c;private _cmd = _c getVariable "command";
            if ((_cmd select 0) == "edit") then {
                _d setVariable ["channelEditIndex",_cmd select 2];["edit",_d] call FIELDLINK_FUNC(radios,programmer);
            } else {
                _cmd call FIELDLINK_FUNC(radios,channels);
                if ((_cmd select 0) == "monitor") then {_c ctrlSetText (["MON: ON","MONITOR"] select (ctrlText _c == "MON: ON"));};
                [{params ["_d"];if (!isNull _d) then {["draw",_d] call FIELDLINK_FUNC(radios,programmer);};},[_d]] call CBA_fnc_execNextFrame;
            };}];
        } forEach [["-","gain",[_slot,-.1],.205,.07],["+","gain",[_slot,.1],.285,.07],[["BOTH","LEFT","RIGHT"] select (_s select (7+_slot)),"ear",_slot,.37,.18],["PRIORITY","priority",_slot,.56,.23]];
    };
    private _p = missionNamespace getVariable ["fieldlink_radios_prioritySlot",-1];
    ["RscText",if (_p < 0) then {"PRIORITY: OFF"} else {format ["PRIORITY: %1 %2",["SR","LR"] select floor (_p/2),["PRI","ADD"] select (_p mod 2)]},.205,.73,.59,.04,.018] call _make;
    private _help = ["RscText","All active frequencies remain audible",.205,.80,.59,.04,.017] call _make;
    _help ctrlSetTooltip "Priority lowers other active streams to 35% while receiving on the chosen slot. Click the same PRIORITY button again to disable. Volume is relative to the radio's master knob. Ear and volume settings stay when swapping channels.";
};
["RscText",["status",_kind] call FIELDLINK_FUNC(radios,channels),.205,.315,.59,.04,.018] call _make;
private _confirmed = (["status",_kind] call FIELDLINK_FUNC(radios,channels)) find "CH " == 0;
private _selected = missionNamespace getVariable ["fieldlink_channelSelected_"+_kind,0];
private _monitors = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_channelMonitors_"+_kind,[]];
{
    private _i = _page*6+_forEachIndex;private _y = .36+_forEachIndex*.05;
    private _label = ["RscText",format ["%1%2 %3",["","> "] select (_i == _selected && {_confirmed}),_i+1,_x select 1],.205,_y,.245,.045,.018] call _make;
    _label ctrlSetTooltip format ["%1 | PRI %2 | ADD %3",_x select 1,[_x select 2] call FIELDLINK_FUNC(radios,formatChannel),[_x select 6] call FIELDLINK_FUNC(radios,formatChannel)];
    {
        _x params ["_text","_mode","_left","_width"];
        private _b = ["fieldlink_radios_programmerButton",_text,_left,_y,_width,.04,.016] call _make;
        _b setVariable ["command",[_mode,_kind,_i]];
        _b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;private _d = ctrlParent _c;private _cmd = _c getVariable "command";
            if ((_cmd select 0) == "edit") then {
                _d setVariable ["channelEditIndex",_cmd select 2];["edit",_d] call FIELDLINK_FUNC(radios,programmer);
            } else {
                _cmd call FIELDLINK_FUNC(radios,channels);
                if ((_cmd select 0) == "monitor") then {_c ctrlSetText (["MON: ON","MONITOR"] select (ctrlText _c == "MON: ON"));};
                [{params ["_d"];if (!isNull _d) then {["draw",_d] call FIELDLINK_FUNC(radios,programmer);};},[_d]] call CBA_fnc_execNextFrame;
            };}];
    } forEach [["EDIT","edit",.455,.09],["SWAP","swap",.55,.10],[["MONITOR","MON: ON"] select ((str [_x select 1,_x select 2,_x select 4,_x select 5]) in _monitors),"monitor",.655,.14]];
} forEach (_rows select [_page*6,6]);
private _button = ["fieldlink_radios_programmerButton","ADD CHANNEL",.205,.68,.26,.04,.018] call _make;
_button ctrlEnable (count _rows < 128);
_button ctrlSetTooltip "Add a personal channel, up to 128 per radio family. Monitor starts scanning its primary frequency automatically.";
_button ctrlAddEventHandler ["ButtonClick",{private _d = ctrlParent (_this select 0);_d setVariable ["channelEditIndex",-1];["edit",_d] call FIELDLINK_FUNC(radios,programmer);}];
// Count selected channel rows across all pages, not deduplicated receiver frequencies.
private _monitorCount = { (str [_x select 1,_x select 2,_x select 4,_x select 5]) in _monitors } count _rows;
["RscText",format ["MONITORING: %1",_monitorCount],.475,.68,.32,.04,.016] call _make;
{
    _x params ["_text","_mode","_left"];
    private _b = ["fieldlink_radios_programmerButton",_text,_left,.73,.20,.04,.018] call _make;
    _b setVariable ["mode",_mode];_b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;[_c getVariable "mode",ctrlParent _c] call FIELDLINK_FUNC(radios,programmer);}];
} forEach [["PREVIOUS","previous",.205],["NEXT","next",.59]];
["RscText",format ["%1 / %2",_page+1,(ceil (count _rows/6)) max 1],.425,.73,.16,.04,.018] call _make;
private _hide = ["fieldlink_radios_programmerButton","HIDE PROGRAMMER",.205,.80,.59,.04,.018] call _make;
_hide ctrlAddEventHandler ["ButtonClick",{["toggle",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,programmer);}];
