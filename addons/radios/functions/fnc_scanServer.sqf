#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only after owner authentication in radios/server. Receive-only, never a PTT state.
params ["_unit","_rows"];
if (count _rows > 512) exitWith {};
if ((_unit getVariable ["fieldlink_handset",[]]) isNotEqualTo []) exitWith {};
private _inventory = [_unit] call FIELDLINK_FUNC(radios,inventory);
private _bands = _inventory apply {[_x] call FIELDLINK_FUNC(radios,base)};
private _valid = [];
{
    if (_x isEqualType [] && {count _x == 3}) then {
        _x params ["_freq","_code","_band"];
        if (_freq isEqualType 0 && {_code isEqualType 0} && {_band in [0,1]} && {floor _freq == _freq} && {floor _code == _code} && {_code >= -1 && {_code <= 9999}} && {(FIELDLINK_RADIO_BASES select _band) in _bands} && {_freq >= ([FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select _band)} && {_freq <= ([FIELDLINK_RADIO_MAX_CHANNEL,FIELDLINK_LR_MAX_CHANNEL] select _band)}) then {_valid pushBackUnique _x;};
    };
} forEach _rows;
private _args = _valid apply {format ["%1 %2 %3",_x select 0,_x select 1,_x select 2]};
FIELDLINK_EXTENSION callExtension format ["radio_scan_peer %1 %2 %3",owner _unit,count _valid,_args joinString " "];
