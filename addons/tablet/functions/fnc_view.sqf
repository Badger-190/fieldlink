#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_d"];
if (isNull _d) exitWith {};
private _m = _d getVariable ["mapControl",controlNull];
if (isNull _m) exitWith {};
if (_mode == "toggle") exitWith {
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);
 ["up"] call FIELDLINK_FUNC(tablet,markerTransform);
 private _r = ctrlPosition _m;
 private _centre = _m ctrlMapScreenToWorld [(_r select 0)+(_r select 2)/2,(_r select 1)+(_r select 3)/2];
 private _scale = ctrlMapScale _m;
 private _next = (_d getVariable ["mapControls",[]]) select (parseNumber (fieldlink_tablet_prefs select 5));
 _m ctrlShow false;_m ctrlEnable false;
 _d setVariable ["mapControl",_next];_next ctrlShow true;_next ctrlEnable true;
 _next setVariable ["cursor",_m getVariable ["cursor",_centre]];
 ctrlMapAnimClear _next;_next ctrlMapAnimAdd [0,_scale,_centre];ctrlMapAnimCommit _next;
 _next setVariable ["ready",diag_frameNo+2];ctrlSetFocus _next;
};
if (_mode == "save") exitWith {
 private _view = _m getVariable ["lastGoodView",[]];
 if (count _view == 3) then {uiNamespace setVariable ["fieldlink_tablet_view",_view];};
};
private _view = uiNamespace getVariable ["fieldlink_tablet_view",[]];
private _scale = 0.15; private _centre = getPosATL player;
if (count _view == 3 && {(_view select 0) == worldName}) then {_scale = _view select 1; _centre = _view select 2;};
[{
 params ["_m","_scale","_centre"];
 if (isNull _m) exitWith {};
 _m ctrlMapSetPosition []; ctrlMapAnimClear _m;
 _m ctrlMapAnimAdd [0,_scale,_centre]; ctrlMapAnimCommit _m;
 _m setVariable ["ready",diag_frameNo+2];
},[_m,_scale,_centre]] call CBA_fnc_execNextFrame;
