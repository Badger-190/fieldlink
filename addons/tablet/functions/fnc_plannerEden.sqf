#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_control",["_value","[]"]];
if (_mode == "save") exitWith {_control getVariable ["plan","[]"]};
if (_mode == "load") exitWith {
 _control setVariable ["plan",_value];private _edit = _control controlsGroupCtrl 100;_edit ctrlShow false;
 private _button = (ctrlParent _control) ctrlCreate ["RscButton",-1,_control];_button ctrlSetPosition ctrlPosition _edit;_button ctrlSetText "OPEN OP BOARD PLANNER";_button ctrlCommit 0;
 _button ctrlAddEventHandler ["ButtonClick",{private _g = ctrlParentControlsGroup (_this select 0);[parseSimpleArray (_g getVariable ["plan","[]"]),_g] call FIELDLINK_FUNC(tablet,plannerOpen);}];
};
