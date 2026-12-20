#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure Eden profile validation. Frequencies are MHz, converted to transport tenths.
params ["_band","_primary","_additional","_channels","_default","_monitors"];
private _low = [100,30] select _band;
private _high = [512,99.9] select _band;
private _frequency = {params ["_value"];_value isEqualType 0 && {finite _value} && {_value >= _low} && {_value <= _high}};
if (!([_primary] call _frequency) || {!([_additional] call _frequency)} || {!(_channels isEqualType [])} || {count _channels > 128} || {!(_monitors isEqualType [])} || {count _monitors > 128} || {!(_default isEqualType 0)} || {_default != floor _default} || {_default < 0} || {_default > count _channels}) exitWith {[]};
private _validCode = {params ["_code"];_code isEqualType "" && {_code == "" || {count _code == 4 && {(toArray _code) findIf {_x < 48 || {_x > 57}} < 0}}}};
if ((_channels findIf {!(_x isEqualType []) || {!(count _x in [3,5])} || {!((_x select 0) isEqualType "")} || {!([_x select 1] call _frequency)} || {!([_x select 2] call _frequency)} || {!([_x param [3,""]] call _validCode)} || {!([_x param [4,""]] call _validCode)}}) >= 0) exitWith {[]};
if ((_monitors findIf {!(_x isEqualType 0) || {_x != floor _x} || {_x < 1} || {_x > count _channels}}) >= 0) exitWith {[]};
if (_default > 0) then {_primary = _channels select (_default-1) select 1;_additional = _channels select (_default-1) select 2;};
private _scan = [];
{private _row = _channels select (_x-1);private _code = _row param [3,""];_scan pushBackUnique [round ((_row select 1)*10),[-1,parseNumber _code] select (_code != ""),_band];} forEach _monitors;
private _row = if (_default > 0) then {_channels select (_default-1)} else {[]};
private _codeP = _row param [3,""];private _codeA = _row param [4,""];
[[round (_primary*10),round (_additional*10),_codeP != "",["0000",_codeP] select (_codeP != ""),_codeA != "",["0000",_codeA] select (_codeA != ""),7,0,0,true],_scan]
