#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_payload","_worldSize"];
if (!(_payload isEqualType []) || {count _payload < 5} || {count _payload > 12}) exitWith {[]};
_payload params ["_pos","_type","_label","_heading","_size"];
if (!(_pos isEqualType []) || {count _pos < 2} || {count _pos > 3} || {!(_pos isEqualTypeAll 0)} || {(_pos findIf {!finite _x}) >= 0}) exitWith {[]};
if (!(_type isEqualType 0) || {!finite _type} || {_type != floor _type} || {_type < 0} || {_type >= count (call fieldlink_fnc_tablet_catalog)}) exitWith {[]};
if (!(_label isEqualType "") || {count _label > 64} || {(toArray _label) findIf {_x < 32} >= 0}) exitWith {[]};
if (!(_heading isEqualType 0) || {!finite _heading} || {!(_size in [0,1,2,3,4,5,6])}) exitWith {[]};
if (abs (_pos select 0) > _worldSize*2 || {abs (_pos select 1) > _worldSize*2}) exitWith {[]};
private _id = _payload param [5,-1]; private _rev = _payload param [6,0];
if (!(_id isEqualType 0) || {!(_rev isEqualType 0)} || {!finite _id} || {!finite _rev}) exitWith {[]};
private _color = _payload param [7,-1]; private _scale = _payload param [8,1];
if (!(_color in [-1,0,1,2,3,4,5,6,7]) || {!(_scale isEqualType 0)} || {!finite _scale} || {_scale < 0.5 || {_scale > 3}}) exitWith {[]};
private _rotation = _payload param [9,0];
if (!(_rotation isEqualType 0) || {!finite _rotation}) exitWith {[]};
private _result = [[_pos select 0,_pos select 1,0],_type,_label,([-1,((_heading mod 360)+360) mod 360] select (_heading != -1)),_size,_id,_rev,_color,_scale,((_rotation mod 360)+360) mod 360];
// Imported planner icons are config classnames, never client-supplied texture paths.
if (count _payload > 10) then {
 private _class = _payload select 10;
 private _rgba = _payload param [11,[1,1,1,1]];
 if (!(_class isEqualType "") || {count _class > 128} || {!isClass (configFile >> "CfgMarkers" >> _class)} || {!(_rgba isEqualType [])} || {count _rgba != 4} || {!(_rgba isEqualTypeAll 0)} || {(_rgba findIf {!finite _x || {_x < 0} || {_x > 1}}) >= 0}) then {_result = [];} else {_result append [_class,_rgba];};
};
_result
