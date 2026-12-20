#include "\z\fieldlink\addons\main\script_function.hpp"
// Use the visual model bottom in WORLD coordinates. This avoids mixing the
// model origin, ATL ground reference and bounding-box minimum.
params ["_object","_ground","_up","_heading"];
_object setDir _heading;
_object setVectorUp _up;
private _bounds = 0 boundingBoxReal _object;
private _min = _bounds select 0;
private _max = _bounds select 1;
private _foot = [((_min select 0)+(_max select 0))/2,((_min select 1)+(_max select 1))/2,_min select 2];
private _offset = (_object modelToWorldWorld _foot) vectorDiff getPosWorld _object;
_object setPosWorld (_ground vectorDiff _offset);
