#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_group",["_value",""]];
private _combo = _group controlsGroupCtrl 100;
if (_mode == "save") exitWith {str [_combo lbData lbCurSel _combo,_group getVariable ["audioFiles",[]]]};
private _selected = "";
if (_value != "") then {private _saved = parseSimpleArray _value;_selected = _saved param [0,"",[""]];};
private _files = call fieldlink_fnc_jamming_intelFiles;
if (_selected != "") then {_files pushBackUnique _selected;};
_group setVariable ["audioFiles",_files];
lbClear _combo;_combo lbAdd "None (text only)";_combo lbSetData [0,""];_combo lbSetCurSel 0;
{private _i = _combo lbAdd _x;_combo lbSetData [_i,_x];if (_x == _selected) then {_combo lbSetCurSel _i;};} forEach _files;
