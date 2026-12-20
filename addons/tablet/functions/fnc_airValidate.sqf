#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_value"];
if (!(_value isEqualType []) || {count _value != 2}) exitWith {[]};
_value params ["_name","_members"];
if (!(_name isEqualType "") || {count _name > 40} || {(toArray _name findIf {_x < 32}) >= 0} || {!(_members isEqualType [])} || {count _members > 32}) exitWith {[]};
private _ids = []; private _copy = []; private _valid = true;
{
 if (!(_x isEqualType []) || {count _x != 2} || {!(_x isEqualTypeAll "")} || {(_x select 0) == ""} || {count (_x select 0) > 64} || {count (_x select 1) > 64} || {(_x select 0) in _ids} || {(toArray ((_x select 0)+(_x select 1)) findIf {_x < 32}) >= 0}) exitWith {_valid = false;};
 _ids pushBack (_x select 0); _copy pushBack (+_x);
} forEach _members;
if (!_valid) exitWith {[]};
[_name,_copy]
