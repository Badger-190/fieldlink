#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_position","_radius",["_spark",false]];
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!hasInterface) exitWith {};
private _viewPosition = AGLToASL (positionCameraToWorld [0,0,0]);
if (_viewPosition vectorDistance _position > _radius*2) exitWith {};
private _volume = missionNamespace getVariable ["fieldlink_emp_effectVolume",0.5];
if (_spark) exitWith {if (_volume>0) then {playSound3D [selectRandom [(FIELDLINK_QPATH(emp,data\spark1.ogg) select [1]),(FIELDLINK_QPATH(emp,data\spark3.ogg) select [1])],objNull,false,_position,_volume,1,40,0,true];};};
if (_volume > 0) then {
 playSound3D [(FIELDLINK_QPATH(emp,data\emp_low_to_high.ogg) select [1]),objNull,false,_position,(_volume*4) min 5,1,_radius*2,0,true];
 playSound3D [(FIELDLINK_QPATH(emp,data\electro_static.ogg) select [1]),objNull,false,_viewPosition,_volume*0.4,1,3,0,true];
};
if (missionNamespace getVariable ["fieldlink_emp_visualEffects",true]) then {
 [_position,_radius] call FIELDLINK_FUNC(emp,worldEffect);
 (["fieldlink_emp_flash"] call BIS_fnc_rscLayer) cutText ["","WHITE IN",0.65];
};
cutText ["EMP detected","PLAIN DOWN",0.3];
