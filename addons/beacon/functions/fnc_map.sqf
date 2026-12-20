#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_map"];
// Cache only a settled live projection. Transfer it explicitly before transitions.
if (!((ctrlParent _map) getVariable ["hud",false]) && {diag_frameNo > (_map getVariable ["viewReadyFrame",1e12])}) then {
 private _p = ctrlPosition _map;
 private _centre = _map ctrlMapScreenToWorld [(_p select 0)+(_p select 2)/2,(_p select 1)+(_p select 3)/2];
 private _scale = ctrlMapScale _map;
 if (count _centre >= 2 && {_centre isEqualTypeAll 0} && {(_centre findIf {!finite _x}) < 0} && {finite _scale} && {_scale > 0}) then {
  _map setVariable ["lastGoodView",[worldName,_scale,_centre]];
 };
};
private _records = if (diag_tickTime-(missionNamespace getVariable ["fieldlink_beacon_received",-10]) <= 2) then {missionNamespace getVariable ["fieldlink_beacon_records",[]]} else {[]};
private _selected = missionNamespace getVariable ["fieldlink_beacon_selected",objNull];
{
 _x params ["_object","_id"];
 if (!isNull _object && {alive _object} && {_object getVariable ["fieldlink_beacon_active",false]} && {!([_object] call FIELDLINK_FUNC(main,empDisabled))}) then {
  _map drawIcon ["\A3\ui_f\data\map\markers\military\flag_CA.paa",[[0.3,0.9,0.65,1],[1,0.65,0.15,1]] select (_object isEqualTo _selected),getPosATL _object,22,22,0,format ["Beacon %1",_id],1,0.035,"RobotoCondensed"];
 };
} forEach _records;
_map drawIcon ["\A3\ui_f\data\map\markers\military\arrow2_CA.paa",[0.25,0.65,1,1],getPosATL player,18,18,getDir player,"",1,0.03,"RobotoCondensed"];
