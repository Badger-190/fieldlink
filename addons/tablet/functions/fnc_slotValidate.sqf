#include "\z\fieldlink\addons\main\script_function.hpp"
// [version, group variable, branch, slot rows, radio programmer rows]. No executable data.
params ["_plan"];
if (!(_plan isEqualType []) || {count _plan != 6}) exitWith {false};
_plan params ["_version","_group","_branch","_slots","_channels","_sideKey"];
private _ref = {params ["_v"];if (!(_v isEqualType "") || {count _v < 1} || {count _v > 100}) exitWith {false};private _a=toArray toLower _v;(_a select 0) in toArray "abcdefghijklmnopqrstuvwxyz_" && {(_a findIf {!(_x in toArray "abcdefghijklmnopqrstuvwxyz_0123456789")}) < 0}};
if (_version isNotEqualTo 1 || {!(_sideKey in ["WEST","EAST","GUER","CIV"])} || {!([_group] call _ref)} || {!(_branch in ["Infantry","Armor","Air"])} || {!(_slots isEqualType [])} || {count _slots < 1} || {count _slots > 128} || {!(_channels isEqualType [])} || {count _channels > 64}) exitWith {false};
private _roles = [_branch] call FIELDLINK_FUNC(tablet,branchRoles);private _seen = [];
private _slotValid = {
 params ["_r"];
 if (!(_r isEqualType []) || {count _r != 8}) exitWith {false};
 _r params ["_refName","_label","_role","_team","_medic","_rto","_lead","_duty"];
 if (!([_refName] call _ref) || {toLower _refName in _seen} || {!(_label isEqualType "")} || {count _label > 64} || {!(_role in _roles)} || {!(_team in ["MAIN","RED","BLUE","GREEN","YELLOW"])} || {!(_medic isEqualType true)} || {!(_rto isEqualType true)} || {!(_lead isEqualType true)} || {!(_duty in ["","artillery","logistics"])}) exitWith {false};
 _seen pushBack toLower _refName;true
};
if ((_slots findIf {!([_x] call _slotValid)}) >= 0) exitWith {false};
private _channelValid = {
 params ["_r"];
 if (!(_r isEqualType []) || {count _r != 5} || {!(_r isEqualTypeAll "")}) exitWith {false};
 _r params ["_name","_pri","_code","_add","_addCode"];
 private _input = [_name,_pri,"",0,["0000",_code] select (_code != ""),_code != ""];
 if (_add != "") then {_input append [_add,["0000",_addCode] select (_addCode != ""),_addCode != ""];};
 if (_add == "" && {_addCode != ""}) exitWith {false};
 ([_input] call FIELDLINK_FUNC(radios,presetValidate)) isNotEqualTo []
};
(_channels findIf {!([_x] call _channelValid)}) < 0
