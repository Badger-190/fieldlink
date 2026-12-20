#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only by the authenticated tablet dispatcher.
params ["_unit","_payload"];
private _records = missionNamespace getVariable ["fieldlink_hacking_intel",createHashMap];
private _data = [_records,side group _unit,_payload] call fieldlink_fnc_tablet_intelData;
if (_data isNotEqualTo []) then {["intel",_data] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];};
