#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic"];
private _raw = _logic getVariable ["Audio",""];
if (_raw == "") exitWith {[]};
private _data = parseSimpleArray _raw;
if (count _data != 2 || {!((_data select 1) isEqualType [])}) exitWith {[]};
private _files = (missionNamespace getVariable ["fieldlink_hacking_audioFiles",[]])+((_data select 1) select {[_x] call fieldlink_fnc_jamming_intelFileValid});
fieldlink_hacking_audioFiles = _files arrayIntersect _files;
if ([_data select 0] call fieldlink_fnc_jamming_intelFileValid) then {["file",_data select 0]} else {[]}
