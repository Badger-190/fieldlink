#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_mode","stop"],["_source",objNull]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
private _cam = missionNamespace getVariable ["fieldlink_tablet_camera",objNull];
if (_mode == "stop") exitWith {
 private _pfh = missionNamespace getVariable ["fieldlink_tablet_cameraPFH",-1];
 if (_pfh >= 0) then {[_pfh] call CBA_fnc_removePerFrameHandler;};
 fieldlink_tablet_cameraPFH = -1;
 if (!isNull _cam) then {_cam cameraEffect ["terminate","back","fieldlinkHelmetFeed"]; camDestroy _cam;};
 fieldlink_tablet_camera = objNull;
 if (!isNull _d) then {(_d displayCtrl 17860) ctrlShow false;};
};
if (_mode == "start") exitWith {
 ["stop"] call fieldlink_fnc_tablet_camera;
 if (isNull _d || {(_d getVariable ["page",""]) != "cameras"} || {!([player,_source] call fieldlink_fnc_tablet_cameraAllowed)}) exitWith {["cameraState","Feed unavailable"] call fieldlink_fnc_tablet_web;};
 private _camera = "camera" camCreate (getPosATL _source);
 fieldlink_tablet_camera = _camera;
 _camera camSetFov .7; _camera camCommit 0;
 _camera cameraEffect ["internal","back","fieldlinkHelmetFeed"];
 "fieldlinkHelmetFeed" setPiPEffect [0];
 (_d displayCtrl 17860) ctrlSetText "#(argb,512,512,1)r2t(fieldlinkHelmetFeed,1.0)";
 (_d displayCtrl 17860) ctrlShow true;
 private _duties = _source getVariable ["fieldlink_tablet_duties",[]];
 private _label = name _source;
 if (count _duties == 5 && {(_duties select 1) >= 0}) then {_label = _label+format [" | Fireteam %1",(_duties select 1)+1];};
 (_d displayCtrl 17861) ctrlSetText _label;
 ["cameraState","LIVE: "+name _source] call fieldlink_fnc_tablet_web;
 fieldlink_tablet_cameraPFH = [{
  _this params ["_args"]; _args params ["_source"];
  ["tick",_source] call fieldlink_fnc_tablet_camera;
 },0,[_source]] call CBA_fnc_addPerFrameHandler;
};
if (_mode == "tick") then {
 if (isNull _d || {(_d getVariable ["page",""]) != "cameras"} || {([player,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {fieldlink_tablet_role == ""} || {!([player,_source] call fieldlink_fnc_tablet_cameraAllowed)}) exitWith {
  ["stop"] call fieldlink_fnc_tablet_camera; ["cameraState","Feed unavailable"] call fieldlink_fnc_tablet_web;
 };
 if (isNull _cam) exitWith {};
 private _dir = eyeDirection _source;
 private _right = vectorNormalized (_dir vectorCrossProduct [0,0,1]);
 if (vectorMagnitude _right < .01) then {_right = vectorNormalized ((vectorDir _source) vectorCrossProduct [0,0,1]);};
 private _up = _right vectorCrossProduct _dir;
 _cam setPosASL ((eyePos _source) vectorAdd (_right vectorMultiply .12) vectorAdd (_dir vectorMultiply .08));
 _cam setVectorDirAndUp [_dir,_up];
};
