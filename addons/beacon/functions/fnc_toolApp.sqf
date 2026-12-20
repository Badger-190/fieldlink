#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_app","home"]];
if (missionNamespace getVariable ["fieldlink_jamming_hackView",false]) then {["hackCancel",missionNamespace getVariable ["fieldlink_jamming_hackTarget",objNull]] call fieldlink_fnc_jamming_request;};
[findDisplay 15550] call fieldlink_fnc_beacon_mapSave;
fieldlink_jamming_hackView = false;
fieldlink_tool_app = _app;
{if (!isNull _x) then {[_x,_x getVariable ["hud",false],true] call fieldlink_fnc_jamming_detectDraw;};} forEach [findDisplay 15550,uiNamespace getVariable ["fieldlink_jamming_hud",displayNull]];
