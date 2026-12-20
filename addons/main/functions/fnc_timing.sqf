#include "\z\fieldlink\addons\main\script_function.hpp"
// Debug-only aggregation. Slow reports are throttled separately for each section.
if !(missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) exitWith {};
params ["_label","_started"];
private _now=diag_tickTime;
private _ms=1000*((_now-_started) max 0);
private _key="fieldlink_main_timing_"+_label;
private _state=missionNamespace getVariable [_key,[_now,0,0,0,-100]];
_state params ["_window","_count","_total","_peak","_lastSlow"];
_count=_count+1;_total=_total+_ms;_peak=_peak max _ms;
if (_ms >= 10 && {_now-_lastSlow >= 2}) then {
 [{format ["Fieldlink timing SLOW: section=%1 ms=%2 server=%3 frame=%4",_label,_ms,isServer,diag_frameNo]}] call FIELDLINK_FUNC(main,rptLog);
 _lastSlow=_now;
};
if (_now-_window >= 10) then {
 [{format ["Fieldlink timing SUMMARY: section=%1 count=%2 avgMs=%3 peakMs=%4 server=%5",_label,_count,_total/_count,_peak,isServer]}] call FIELDLINK_FUNC(main,rptLog);
 _window=_now;_count=0;_total=0;_peak=0;
};
missionNamespace setVariable [_key,[_window,_count,_total,_peak,_lastSlow]];
