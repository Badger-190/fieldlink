#include "..\script_component.hpp"
disableSerialization;
params ["_mode","_d"];
if (isNull _d) exitWith {};
private _m = _d displayCtrl 17810;
if (isNull _m) exitWith {};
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
