#include "\z\fieldlink\addons\main\script_function.hpp"
if !(missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) exitWith {};
private _now=diag_tickTime;
private _previous=missionNamespace getVariable ["fieldlink_main_previousFrame",_now];
missionNamespace setVariable ["fieldlink_main_previousFrame",_now];
private _ms=1000*(_now-_previous);
if (_ms>=50 && {_now-(missionNamespace getVariable ["fieldlink_main_frameLogAt",-10])>=1}) then {
 missionNamespace setVariable ["fieldlink_main_frameLogAt",_now];
 [{format ["Fieldlink frame gap: ms=%1 frame=%2 focused=%3 server=%4 fps=%5",_ms,diag_frameNo,isGameFocused,isServer,diag_fps]}] call FIELDLINK_FUNC(main,rptLog);
};
