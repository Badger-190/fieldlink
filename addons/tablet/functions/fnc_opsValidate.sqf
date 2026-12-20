#include "\z\fieldlink\addons\main\script_function.hpp"
// Mission plan: title, source strokes, source markers, named polygon phases.
params ["_p","_world"];
if (!(_p isEqualType []) || {count _p != 4} || {count str _p > 180000}) exitWith {false};
_p params ["_title","_strokes","_markers","_phases"];
if (!(_title isEqualType "") || {count _title > 80} || {!(_strokes isEqualType [])} || {count _strokes > 64} || {!(_markers isEqualType [])} || {count _markers > 96} || {!(_phases isEqualType [])} || {count _phases > 24}) exitWith {false};
if ((_strokes findIf {!([_x,_world] call FIELDLINK_FUNC(tablet,drawingValidate))}) >= 0) exitWith {false};
if ((_markers findIf {([_x,_world] call FIELDLINK_FUNC(tablet,markerValidate)) isEqualTo []}) >= 0) exitWith {false};
private _valid = true;
{
 if (!(_x isEqualType []) || {count _x != 3}) exitWith {_valid = false;};
 _x params ["_name","_text","_rect"];
 if (!(_name isEqualType "") || {count _name > 80} || {!(_text isEqualType "")} || {count _text > 2000} || {!(_rect isEqualType [])}) exitWith {_valid = false;};
 if (_rect isEqualTypeAll 0) then {
  if (!(count _rect in [4,5]) || {(_rect findIf {!finite _x}) >= 0} || {(_rect param [4,0]) < 0 || {(_rect param [4,0]) >= 360}} || {(_rect select 2)-(_rect select 0) < 1} || {(_rect select 3)-(_rect select 1) < 1}) then {_valid = false;};
 };
 if (!_valid || {!( ["valid",_rect] call FIELDLINK_FUNC(tablet,opsArea))}) exitWith {_valid = false;};
 private _points = ["points",_rect] call FIELDLINK_FUNC(tablet,opsArea);
 if ((_points findIf {abs (_x select 0) > _world*2 || {abs (_x select 1) > _world*2}}) >= 0) exitWith {_valid = false;};
} forEach _phases;
_valid
