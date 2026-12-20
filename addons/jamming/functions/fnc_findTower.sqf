#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_position",["_radius",100]];
private _best = objNull;private _distance = _radius;
{
 private _d = _position distance2D _y;
 if (alive _y && {_d <= _distance}) then {_best = _y;_distance = _d;};
} forEach (missionNamespace getVariable ["fieldlink_radios_towerObjects",createHashMap]);
_best
