#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_kind","_data",["_diagnostics",[]]];
if (_kind == "notice") then {systemChat ("Fieldlink: " + _data);};
if (_kind == "records") then {
 fieldlink_beacon_records = _data;fieldlink_beacon_received = diag_tickTime;
 private _snapshot = [count _data,_diagnostics];
 if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false] && {_snapshot isNotEqualTo (missionNamespace getVariable ["fieldlink_beacon_scanDiagnostic",[]])}) then {
  fieldlink_beacon_scanDiagnostic = _snapshot;
  [{format ["Fieldlink beacon scan: detected=%1 eligible-side active checks [id,alive,hidden,detached,notCargo,inRange]=%2",count _data,_diagnostics]}] call FIELDLINK_FUNC(main,rptLog);
 };
};
if (_kind == "begin") then {["begin",_data] call fieldlink_fnc_beacon_placement;};
if (_kind == "cancel") then {
 private _state = missionNamespace getVariable ["fieldlink_beacon_placement",[]];
 if (count _state > 6 && {(_state select 6) == _data}) then {["cancel"] call fieldlink_fnc_beacon_placement;};
};

if (_kind == "detected" && {hasInterface} && {!isNull player} && {alive player} && {([player,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {
 playSound "fieldlink_beacon_alert";
};
