#include "\z\fieldlink\addons\main\script_function.hpp"
// UI failures must not interrupt the native radio heartbeat.
disableSerialization;
if (!hasInterface || {isNull player}) exitWith {};
["hook"] call FIELDLINK_FUNC(radios,pttUi);
[] call FIELDLINK_FUNC(radios,presetWatch);
private _display = findDisplay FIELDLINK_RADIO_IDD;
if (!isNull _display) then {["draw",_display] call FIELDLINK_FUNC(radios,programmer);};
// A local readiness indicator, never a promise that another radio received us.
private _statusControl = uiNamespace getVariable [FIELDLINK_QVAR(radios,statusControl),controlNull];
private _parent = if (isNull _display) then {findDisplay 46} else {_display};
if (isNull _parent) exitWith {};
if (!isNull _statusControl && {ctrlParent _statusControl != _parent}) then {ctrlDelete _statusControl;_statusControl=controlNull;};
private _status = FIELDLINK_EXTENSION callExtension "radio_status";
private _transmitting = _status in ["TRANSMITTING SR","TRANSMITTING LR"];
private _scanning = missionNamespace getVariable ["fieldlink_radios_scanning",false];
private _handset = player getVariable ["fieldlink_handset",[]];
private _notice = missionNamespace getVariable ["fieldlink_channelNotice",["SR",0]];
private _channelNotice = diag_tickTime < (_notice select 1);
private _show = _channelNotice || !isNull _display || {_transmitting} || {_scanning} || {_handset isNotEqualTo []};
if (_show && {isNull _statusControl}) then {
    _statusControl = _parent ctrlCreate ["RscStructuredText",-1];
    uiNamespace setVariable [FIELDLINK_QVAR(radios,statusControl),_statusControl];
    _statusControl ctrlSetPosition [safeZoneX+safeZoneW*0.70,safeZoneY+safeZoneH*0.94,safeZoneW*0.28,safeZoneH*0.035];
    _statusControl ctrlSetFontHeight (safeZoneH*0.021);
    _statusControl ctrlSetBackgroundColor [0,0,0,0.7];
    _statusControl ctrlCommit 0;
};
if (!isNull _statusControl) then {
    private _gameplay = isNull _display;
    private _width = [0.46,0.14] select _gameplay;
    if (_gameplay && {_handset isNotEqualTo [] || {_channelNotice}}) then {_width = 0.22;};
    private _height = [0.06,0.08] select _gameplay;
    _statusControl ctrlSetPosition [safeZoneX+safeZoneW*(0.998-_width),safeZoneY+safeZoneH*(0.998-_height),safeZoneW*_width,safeZoneH*_height];
    _statusControl ctrlCommit 0;
    _statusControl ctrlShow _show;
    private _text = "RADIO: "+_status;
    if (_gameplay && {_transmitting}) then {
        private _long = _status == "TRANSMITTING LR";
        private _additionalKey = [FIELDLINK_QVAR(radios,additionalPTT),FIELDLINK_QVAR(radios,longAdditionalPTT)] select _long;
        private _additional = missionNamespace getVariable [_additionalKey,false];
        private _selectedKey = [FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select _long;
        private _class = missionNamespace getVariable [_selectedKey,""];
        private _state = FIELDLINK_VAR(radios,clientStates) getOrDefault [_class,[]];
        private _channel = ["status",["SR","LR"] select _long] call FIELDLINK_FUNC(radios,channels);
        _channel = ((_channel splitString "<>&") joinString " ");
        _text = format ["%1: %2 | %3<br/>PRI: %4 MHz<br/>ADD: %5 MHz",["SR","LR"] select _long,["PRI","ADD"] select _additional,_channel,[_state param [0,0]] call FIELDLINK_FUNC(radios,formatChannel),[_state param [1,0]] call FIELDLINK_FUNC(radios,formatChannel)];
    };
    if (_gameplay && {!_transmitting} && {_scanning}) then {
        private _scan = FIELDLINK_EXTENSION callExtension "radio_scan_status";
        if (parseNumber _scan > 0) then {_scan = "HEARING "+([parseNumber _scan] call FIELDLINK_FUNC(radios,formatChannel));};
        _text = "SCAN: "+_scan;
    };
    if (!isNull _display && {missionNamespace getVariable [FIELDLINK_QVAR(radios,gameBackground),true]}) then {
        _text = format ["%1 | Background: %2",_status,FIELDLINK_EXTENSION callExtension "game_background_status"];
    };
    if (_gameplay && {_channelNotice} && {!_transmitting}) then {
        private _kind = _notice select 0;
        _text = _kind+": "+((["status",_kind] call FIELDLINK_FUNC(radios,channels)) splitString "<>&" joinString " ");
    };
    if (_handset isNotEqualTo []) then {
        private _state = _handset select 3;
        _text = format ["%1 HANDSET: %2<br/>PRI %3 | ADD %4",["SR","LR"] select (_handset select 6),_status,[_state select 0] call FIELDLINK_FUNC(radios,formatChannel),[_state select 1] call FIELDLINK_FUNC(radios,formatChannel)];
    };
    _statusControl ctrlSetStructuredText parseText _text;
    _statusControl ctrlSetTooltip "Local radio status. READY and TRANSMITTING do not confirm delivery. Check channel and encryption with your recipient if no reply is heard.";
    _statusControl ctrlSetTextColor ([[1,0.8,0.35,1],[0.6,1,0.65,1]] select (_transmitting || {_status == "READY"}));
};
