#include "\z\fieldlink\addons\main\script_function.hpp"
// UI/module input -> validated server record, or [] on failure.
params ["_data"];
if (!(_data isEqualType []) || {!(count _data in [6,9])}) exitWith {[]};
_data params ["_name","_frequency","_kind","_audience","_code","_protected"];
if (!(_name isEqualType "") || {!(_frequency isEqualType "")} || {!(_kind in ["","SR","LR"])} || {!(_audience in [0,1,2,3,4])} || {!(_code isEqualType "")} || {!(_protected isEqualType true)}) exitWith {[]};
if (count _name < 1 || {count _name > 24} || {(toArray _name) findIf {_x < 32} >= 0}) exitWith {[]};
if (count _frequency < 2 || {count _frequency > 5} || {(toArray _frequency) findIf {!(_x in [46,48,49,50,51,52,53,54,55,56,57])} >= 0}) exitWith {[]};
private _channel = round ((parseNumber _frequency)*10);
private _canonical = format ["%1.%2",floor (_channel/10),_channel mod 10];
if (!(_frequency in [_canonical,[_channel] call FIELDLINK_FUNC(radios,formatChannel)])) exitWith {[]};
if (_kind == "") then {_kind = ["SR","LR"] select (_channel <= FIELDLINK_LR_MAX_CHANNEL);};
private _minimum = [FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select (_kind == "LR");
private _maximum = [FIELDLINK_RADIO_MAX_CHANNEL,FIELDLINK_LR_MAX_CHANNEL] select (_kind == "LR");
if (_channel < _minimum || {_channel > _maximum} || {count _code != 4} || {(toArray _code) findIf {_x < 48 || {_x > 57}} >= 0}) exitWith {[]};
private _result = [_name,_channel,_kind,_audience,_code,_protected];
if (count _data == 9) then {
    private _other = [[_name,_data select 6,_kind,_audience,_data select 7,_data select 8]] call FIELDLINK_FUNC(radios,presetValidate);
    if (_other isEqualTo []) then {_result = [];} else {_result append [_other select 1,_other select 4,_other select 5];};
};
_result
