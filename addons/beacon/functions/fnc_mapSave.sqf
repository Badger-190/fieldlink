#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_display"];
if (isNull _display || {_display getVariable ["hud",false]}) exitWith {};
private _map = _display displayCtrl 15903;
if (isNull _map) exitWith {};
private _view = _map getVariable ["lastGoodView",[]];
if (count _view == 3) then {uiNamespace setVariable ["fieldlink_beacon_savedMapView",+_view];};
