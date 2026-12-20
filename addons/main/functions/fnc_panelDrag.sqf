#include "\z\fieldlink\addons\main\script_function.hpp"
// Root-control handset layouts only. Bounds exclude transparent texture padding.
disableSerialization;
params ["_mode","_d",["_key",""],["_bounds",[]],["_grip",[]]];
if (isNull _d) exitWith {};
if (_mode == "init") exitWith {
 _d setVariable ["fieldlink_panelKey",_key];
 _d setVariable ["fieldlink_panelBounds",_bounds];
 _d setVariable ["fieldlink_panelGrip",_grip];
 _d setVariable ["fieldlink_panelControls",(allControls _d) apply {[_x,ctrlPosition _x]}];
 private _saved = uiNamespace getVariable [_key,[0,0]];
 _d setVariable ["fieldlink_panelOffset",[(_saved select 0)*safeZoneW,(_saved select 1)*safeZoneH]];
 ["apply",_d] call FIELDLINK_FUNC(main,panelDrag);
 _d displayAddEventHandler ["MouseButtonDown",{
  params ["_d","_button"];
  if (_button != 0) exitWith {false};
  private _m = getMousePosition;
  private _p = _d getVariable "fieldlink_panelGrip";
  private _o = _d getVariable "fieldlink_panelOffset";
  private _x = (_m select 0)-(_o select 0);private _y = (_m select 1)-(_o select 1);
  if (_x >= (_p select 0) && {_x <= (_p select 0)+(_p select 2)} && {_y >= (_p select 1)} && {_y <= (_p select 1)+(_p select 3)}) then {
   _d setVariable ["fieldlink_panelDrag",[_m,+_o]];
  };
  false
 }];
 _d displayAddEventHandler ["MouseMoving",{["move",_this select 0] call FIELDLINK_FUNC(main,panelDrag);}];
 _d displayAddEventHandler ["MouseButtonUp",{if ((_this select 1) == 0) then {(_this select 0) setVariable ["fieldlink_panelDrag",[]];};false}];
};
if (_mode == "move" && {(_d getVariable ["fieldlink_panelDrag",[]]) isEqualTo []}) exitWith {};
if (_mode == "move") then {
 private _start = _d getVariable ["fieldlink_panelDrag",[]];
 if (_start isNotEqualTo []) then {
  private _m = getMousePosition;private _from = _start select 0;private _offset = _start select 1;
  _d setVariable ["fieldlink_panelOffset",[(_offset select 0)+(_m select 0)-(_from select 0),(_offset select 1)+(_m select 1)-(_from select 1)]];
 };
};
private _b = _d getVariable "fieldlink_panelBounds";
private _o = +(_d getVariable "fieldlink_panelOffset");
_o set [0,((_o select 0) max (safeZoneX-(_b select 0))) min (safeZoneX+safeZoneW-(_b select 0)-(_b select 2))];
_o set [1,((_o select 1) max (safeZoneY-(_b select 1))) min (safeZoneY+safeZoneH-(_b select 1)-(_b select 3))];
_d setVariable ["fieldlink_panelOffset",_o];
uiNamespace setVariable [_d getVariable "fieldlink_panelKey",[(_o select 0)/safeZoneW,(_o select 1)/safeZoneH]];
{
 _x params ["_c","_original"];
 private _p = +_original;
 _p set [0,(_p select 0)+(_o select 0)];_p set [1,(_p select 1)+(_o select 1)];
 _c ctrlSetPosition _p;_c ctrlCommit 0;
} forEach (_d getVariable "fieldlink_panelControls");
