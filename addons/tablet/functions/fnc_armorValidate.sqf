#include "\z\fieldlink\addons\main\script_function.hpp"
// Profiles are templates only. The server resolves identities and authority.
params ["_value",["_limit",24]];
if (!(_value isEqualType []) || {count _value != 3}) exitWith {[]};
_value params ["_name","_type","_members"];
if (!(_name isEqualType "") || {count _name > 40} || {(toArray _name findIf {_x < 32}) >= 0} || {!(_type in ["Tank","Artillery","Mechanized"])} || {!(_members isEqualType [])} || {count _members > _limit}) exitWith {[]};
private _seen = []; private _valid = true; private _copy = [];
{
 if (!(_x isEqualType []) || {count _x != 2} || {!((_x select 0) isEqualType "")} || {!((_x select 1) isEqualType "")} || {count (_x select 0) > 64} || {(_x select 0) == ""} || {count (_x select 1) > 64} || {(toArray ((_x select 0)+(_x select 1)) findIf {_x < 32}) >= 0} || {(_x select 0) in _seen}) exitWith {_valid = false;};
 _seen pushBack (_x select 0); _copy pushBack (+_x);
} forEach _members;
if (!_valid) exitWith {[]};
[_name,_type,_copy]
