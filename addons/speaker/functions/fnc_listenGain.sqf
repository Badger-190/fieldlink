#include "\z\fieldlink\addons\main\script_function.hpp"
// Client-only listening policy. Player identity follows the source, not the controller or emitter.
params ["_volume","_muted","_uid","_players"];
if (_muted || {_uid != "" && {(_players findIf {(_x select 0) == _uid}) >= 0}}) exitWith {0};
(_volume max 0) min 1
