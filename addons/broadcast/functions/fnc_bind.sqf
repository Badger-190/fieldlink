#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
if (isNull _object) exitWith {};
if (!(_object getVariable ["fieldlink_broadcast_aceBound",false]) && {!isNil "ace_interact_menu_fnc_createAction"} && {!isNil "ace_interact_menu_fnc_addActionToObject"}) then {
 private _action=["fieldlink_broadcast","Operate broadcast station","",{["open",_target] call FIELDLINK_FUNC(broadcast,ui);},{damage _target < 1 && {alive _player}}, {},[],{
  private _point=_target selectionPosition "interaction";
  if (_point isEqualTo [0,0,0]) then {_point=boundingCenter _target;};
  _point
 },5] call ace_interact_menu_fnc_createAction;
 [_object,0,[],_action] call ace_interact_menu_fnc_addActionToObject;
 _object setVariable ["fieldlink_broadcast_aceBound",true];
 [{format ["Fieldlink broadcast ACE action attached: %1",typeOf _object]}] call FIELDLINK_FUNC(main,rptLog);
};
if !(_object getVariable ["fieldlink_broadcast_scrollBound",false]) then {
 _object addAction ["Operate broadcast station",{["open",_this select 0] call FIELDLINK_FUNC(broadcast,ui);},nil,1.5,true,true,"","alive _this && {damage _target < 1}",5];
 _object setVariable ["fieldlink_broadcast_scrollBound",true];
 [{format ["Fieldlink broadcast scroll action attached: %1",typeOf _object]}] call FIELDLINK_FUNC(main,rptLog);
};
