#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_action","hud"]];
if (_action in ["close","minimize"] && {!isNil "fieldlink_fnc_beacon_mapSave"}) then {[findDisplay 15550] call fieldlink_fnc_beacon_mapSave;};
switch (_action) do {
 case "close": {["hackCancel",missionNamespace getVariable ["fieldlink_jamming_hackTarget",objNull]] call fieldlink_fnc_jamming_request;fieldlink_jamming_hackView = false;fieldlink_jamming_visible = false;( "fieldlink_detector" call BIS_fnc_rscLayer) cutText ["","PLAIN"];private _d = findDisplay 15550;if (!isNull _d) then {_d closeDisplay 2;};};
 case "minimize": {fieldlink_jamming_small = !fieldlink_jamming_small;[findDisplay 15550,false,true] call fieldlink_fnc_jamming_detectDraw;};
 case "hud": {if (fieldlink_jamming_visible) then {( "fieldlink_detector" call BIS_fnc_rscLayer) cutRsc ["fieldlink_jamming_detectorHud","PLAIN"];};};
};
