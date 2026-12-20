#include "\z\fieldlink\addons\main\script_function.hpp"
// Portable Eden attribute: [version,company,side,[[id,name,type,branch,HQ group,[[id,name,type,group]]]]].
params ["_data"];
if (!(_data isEqualType []) || {count _data != 4}) exitWith {false};
_data params ["_version","_company","_side","_platoons"];
private _text = {params ["_v","_max"];_v isEqualType "" && {count _v > 0} && {(toArray _v findIf {_x > 32}) >= 0} && {count _v <= _max}};
private _ref = {params ["_v"];_v isEqualType "" && {count _v <= 100} && {(_v == "") || {private _a = toArray toLower _v;(_a select 0) in (toArray "abcdefghijklmnopqrstuvwxyz_") && {(_a findIf {!(_x in (toArray "abcdefghijklmnopqrstuvwxyz_0123456789"))}) < 0}}}};
if (_version isNotEqualTo 1 || {!([_company,80] call _text)} || {!(_side in ["WEST","EAST","GUER","CIV"])} || {!(_platoons isEqualType [])} || {count _platoons < 1} || {count _platoons > 32}) exitWith {false};
private _ids = [];private _groups = [];private _count = 0;
private _squadValid = {
 params ["_row"];
 if (!(_row isEqualType []) || {count _row != 4}) exitWith {false};
 _row params ["_id","_name","_type","_group"];
 if (!([_id,64] call _text) || {_id in _ids} || {!([_name,80] call _text)} || {!([_type,40] call _text)} || {!([_group] call _ref)} || {_group == ""} || {toLower _group in _groups}) exitWith {false};
 _ids pushBack _id;_groups pushBack toLower _group;_count = _count+1;_count <= 256
};
private _platoonValid = {
 params ["_row"];
 if (!(_row isEqualType []) || {count _row != 6}) exitWith {false};
 _row params ["_id","_name","_type","_branch","_hq","_squads"];
 if (!([_id,64] call _text) || {_id in _ids} || {!([_name,80] call _text)} || {!([_type,40] call _text)} || {!(_branch in ["Infantry","Armor","Air"])} || {!([_hq] call _ref)} || {!(_squads isEqualType [])} || {count _squads > 64}) exitWith {false};
 _ids pushBack _id;
 if (_hq != "" && {toLower _hq in _groups}) exitWith {false};
 if (_hq != "") then {_groups pushBack toLower _hq;};
 (_squads findIf {!([_x] call _squadValid)}) < 0
};
(_platoons findIf {!([_x] call _platoonValid)}) < 0
