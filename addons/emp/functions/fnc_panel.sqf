#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_logic","_target"];
private _deviceSetup = typeOf _logic == "fieldlink_emp_deviceZeus";
private _protection = typeOf _logic == "fieldlink_emp_protectionZeus";
if ((_protection || {typeOf _logic == "fieldlink_emp_deviceZeus"}) && {isNull _target}) exitWith {cutText ["Place this module on the target object.","PLAIN DOWN"];deleteVehicle _logic;};
private _parent = findDisplay 312;
if (isNull _parent) exitWith {};
private _display = _parent createDisplay "fieldlink_emp_dialog";
_display setVariable ["logic",_logic];_display setVariable ["target",_target];_display setVariable ["protection",_protection];
private _create = {
 params ["_class","_id","_text","_rect"];
 private _c = _display ctrlCreate [_class,_id];_c ctrlSetPosition _rect;_c ctrlSetText _text;_c ctrlCommit 0;_c
};
private _bg = ["RscText",-1,"",[0.15,0.02,0.7,0.96]] call _create;_bg ctrlSetBackgroundColor [0.04,0.06,0.04,0.98];
["RscText",-1,[["FIELDLINK / EMP PULSE","FIELDLINK / EMP DEVICE"] select _deviceSetup,"FIELDLINK / EMP PROTECTION"] select _protection,[0.18,0.04,0.64,0.05]] call _create;
private _fields = if (_protection) then {[["Resistance (-1 inherits)",str (_target getVariable ["fl_emp_resistance",-1])],["Recovery: inherit / timer / repair",_target getVariable ["fl_emp_recovery_type",""]],["Recovery seconds (-1 inherits, 0 never)",str (_target getVariable ["fl_emp_recovery_time",-1])],["Intercom resistance (-1 inherits)",str (_target getVariable ["fl_emp_intercom_resistance",-1])]]} else {[["Radius (metres)","500"],["Pulse strength (0-100)","100"],["Mode (-1 settings, 0 Arcade, 1 Realism)","-1"],["Reusable cooldown (seconds)","60"]]};
{
 ["RscText",-1,_x select 0,[0.18,0.11+0.1*_forEachIndex,0.64,0.04]] call _create;
 ["RscEdit",100+_forEachIndex,_x select 1,[0.18,0.15+0.1*_forEachIndex,0.64,0.045]] call _create;
} forEach _fields;
if (!_protection) then {
 {
  private _cb = ["RscCheckbox",200+_forEachIndex,"",[0.18,0.54+0.055*_forEachIndex,0.04,0.04]] call _create;_cb cbSetChecked (_forEachIndex != 0);
  ["RscText",-1,_x,[0.23,0.54+0.055*_forEachIndex,0.58,0.04]] call _create;
 } forEach ["Reusable device","Vehicles","Electronic equipment","Vehicle intercoms","Sound / visual effects"];
};
private _button = ["RscButton",300,[["Fire EMP","Create device"] select _deviceSetup,"Apply protection"] select _protection,[0.18,0.86,0.3,0.06]] call _create;
_button ctrlAddEventHandler ["ButtonClick",{
 private _d = ctrlParent (_this select 0);private _logic = _d getVariable "logic";private _target = _d getVariable "target";
 private _texts = [100,101,102,103] apply {ctrlText (_d displayCtrl _x)};
 private _numbers = if (_d getVariable "protection") then {[_texts select 0,_texts select 2,_texts select 3]} else {_texts};
 if ((_numbers findIf {_x == "" || {((toArray _x) findIf {!(_x in [45,46,48,49,50,51,52,53,54,55,56,57])}) >= 0}}) >= 0) exitWith {cutText ["Enter numbers in the numeric fields.","PLAIN DOWN"];};
 if (_d getVariable "protection") then {
  private _type = toLower (_texts select 1);if (_type == "inherit") then {_type = "";};
  if (!(_type in ["","timer","repair"])) exitWith {cutText ["Recovery must be inherit, timer, or repair.","PLAIN DOWN"];};
  [player,"protection",_target,[parseNumber (_texts select 0),_type,parseNumber (_texts select 2),parseNumber (_texts select 3)]] remoteExecCall [FIELDLINK_QFUNC(emp,request),2];
  deleteVehicle _logic;
 } else {
  private _data = _texts apply {parseNumber _x};{_data pushBack cbChecked (_d displayCtrl _x);} forEach [200,201,202,203,204];_data pushBack _target;
  [player,["pulse","device"] select (typeOf _logic == "fieldlink_emp_deviceZeus"),_logic,_data] remoteExecCall [FIELDLINK_QFUNC(emp,request),2];
 };
 _d closeDisplay 1;
}];
private _cancel = ["RscButton",301,"Cancel",[0.52,0.86,0.3,0.06]] call _create;
_cancel ctrlAddEventHandler ["ButtonClick",{private _d = ctrlParent (_this select 0);deleteVehicle (_d getVariable "logic");_d closeDisplay 2;}];
