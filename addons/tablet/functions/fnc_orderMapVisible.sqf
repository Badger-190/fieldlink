#include "\z\fieldlink\addons\main\script_function.hpp"
// Input is an already authorized client order row. Replay never grants access.
params ["_row","_uid","_debrief","_replay"];
if (_debrief || {(_row select 0) in _replay}) exitWith {true};
!(_row select 9) && {if ((_row select 1) == _uid) then {((_row select 7) findIf {(_x select 2) != "Complete"}) >= 0} else {((_row select 7) findIf {(_x select 0) == _uid && {(_x select 2) != "Complete"}}) >= 0}}
