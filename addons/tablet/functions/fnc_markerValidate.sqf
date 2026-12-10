#include "..\script_component.hpp"
params ["_payload","_worldSize"];
if (!(_payload isEqualType []) || {count _payload < 5} || {count _payload > 7}) exitWith {[]};
_payload params ["_pos","_type","_label","_heading","_size"];
if (!(_pos isEqualType []) || {count _pos < 2} || {count _pos > 3} || {!(_pos isEqualTypeAll 0)} || {(_pos findIf {!finite _x}) >= 0}) exitWith {[]};
if (!(_type isEqualType 0) || {!finite _type} || {_type != floor _type} || {_type < 0} || {_type >= count (call fieldlink_fnc_tablet_catalog)}) exitWith {[]};
if (!(_label isEqualType "") || {count _label > 64} || {(toArray _label) findIf {_x < 32} >= 0}) exitWith {[]};
if (!(_heading isEqualType 0) || {!finite _heading} || {!(_size in [0,1,2,3,4,5])}) exitWith {[]};
if (abs (_pos select 0) > _worldSize*2 || {abs (_pos select 1) > _worldSize*2}) exitWith {[]};
private _id = _payload param [5,-1]; private _rev = _payload param [6,0];
if (!(_id isEqualType 0) || {!(_rev isEqualType 0)} || {!finite _id} || {!finite _rev}) exitWith {[]};
[[_pos select 0,_pos select 1,0],_type,_label,([-1,((_heading mod 360)+360) mod 360] select (_heading != -1)),_size,_id,_rev]
