#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_map"];
private _d = ctrlParent _map;
private _obj = uiNamespace getVariable ["fieldlink_jamming_object",objNull];if (isNull _obj) exitWith {};
private _p = getPosATL _obj;
private _r = _d getVariable ["range",5000];private _b = _d getVariable ["bearing",0];private _directional = _d getVariable ["directional",false];
private _s = _obj getVariable ["fieldlink_jamming_state",[]];
if (count _s == 8 && {_s select 1}) then {_r = _s select 2;_b = _s select 3;_directional = _s select 7;};
private _color = [1,0.7,0.15,1];
_map drawIcon ["\A3\ui_f\data\map\markers\military\dot_CA.paa",_color,_p,22,22,0,"Jammer",1,0.04,"RobotoCondensed"];
if (_directional) then {
 private _end = _p vectorAdd [sin _b*_r,cos _b*_r,0];
 private _left = _end vectorAdd [cos _b*1000,-sin _b*1000,0];
 private _right = _end vectorAdd [-cos _b*1000,sin _b*1000,0];
 _map drawTriangle [[_p,_left,_right],[1,0.65,0.08,0.28],"#(rgb,1,1,1)color(1,1,1,1)"];
 _map drawLine [_p,_left,_color];_map drawLine [_left,_right,_color];_map drawLine [_right,_p,_color];
} else {
 _map drawEllipse [_p,_r,_r,0,[1,0.65,0.08,0.25],"#(rgb,1,1,1)color(1,1,1,1)"];
 _map drawEllipse [_p,_r,_r,0,_color,""];
};
