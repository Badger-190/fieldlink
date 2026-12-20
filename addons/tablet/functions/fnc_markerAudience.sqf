#include "\z\fieldlink\addons\main\script_function.hpp"
// Compatibility for markers created before explicit formation audiences.
params ["_uid","_author","_targets"];
private _s = fieldlink_tablet_sessions getOrDefault [_author,[]];
private _audience = [_author,_s param [2,""],_targets] call FIELDLINK_FUNC(tablet,markerDefaultAudience);
"side" in _audience || {(_targets findIf {(_x select 0) in _audience && {_uid in (_x select 2)}}) >= 0}
