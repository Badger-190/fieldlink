#include "\z\fieldlink\addons\main\script_function.hpp"
// The Data Terminal is a static object: place its ASL reference on support.
// Raw visual/geometry bounds include oversized extents and must not add lift.
params ["_object","_ground","_up","_heading"];
_object setDir _heading;
_object setVectorUp _up;
_object setPosASL _ground;
