// Original layout demonstration. Reuses live Fieldlink controls and their handlers.
disableSerialization;
params ["_display","_screen","_context"];
private _place = {
 params ["_c","_rect"];_rect params ["_x","_y","_w","_h"];
 _c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlCommit 0;
};
if (_screen == "Tablet") exitWith {
 (_display displayCtrl 17801) ctrlSetText "#(argb,8,8,3)color(0.16,0.19,0.24,1)";true
};
if (_screen == "SignalTool") exitWith {
 (_display displayCtrl 15558) ctrlSetText "#(argb,8,8,3)color(0.16,0.19,0.24,1)";true
};
if (_screen == "Programmer") exitWith {
 _context params ["_kind","_tab","_group","_w","_h"];
 // Keep the stock child coordinate system while moving the entire programmer.
 _group ctrlSetPosition [safeZoneX+safeZoneW*.66,safeZoneY+safeZoneH*.12,_w,_h];_group ctrlCommit 0;
 private _toggle = _display getVariable ["programmerToggle",controlNull];
 [_toggle,[.36,.71,.20,.04]] call _place;true
};
if (!(_screen in ["SR","LR","Phone"])) exitWith {true};
// Stop the stock drag snapshot from restoring its original geometry later.
_display setVariable ["fieldlink_panelControls",[]];
_display setVariable ["fieldlink_panelBounds",[safeZoneX,safeZoneY,safeZoneW,safeZoneH]];
_display setVariable ["fieldlink_panelGrip",[0,0,0,0]];
_display setVariable ["fieldlink_panelOffset",[0,0]];
_display setVariable ["fieldlink_panelDrag",[]];
private _phone = _screen == "Phone";
{
 private _role = _x getVariable ["fieldlink_uiRole",""];
 if (_role == "frame") then {
  _x ctrlSetText "#(argb,8,8,3)color(0.68,0.74,0.78,1)";
  [_x,[.035,.13,.58,.65]] call _place;
 };
 private _action = _x getVariable ["fieldlink_short_range_action",""];
 if (_phone) then {_action = _x getVariable ["fieldlink_phone_action",_x getVariable ["fieldlink_phone_digit",""]];};
 if (_action != "") then {
  private _digits = ["1","2","3","4","5","6","7","8","9","*","0","#"];
  if (!_phone) then {_digits set [9,"."];_digits set [11,"protect"];};
  private _i = _digits find _action;
  private _rect = [];
  if (_i >= 0) then {_rect = [.07+(_i mod 3)*.065,.39+floor (_i/3)*.075,.055,.06];} else {
   private _actions = if (_phone) then {["open","back","call","end","up","down"]} else {["primary","additional","code","enter","clear","up","down","volume","radio"]};
   private _j = _actions find _action;
   if (_j >= 0) then {_rect = [.30+(_j mod 3)*.095,.43+floor (_j/3)*.075,.085,.06];};
  };
  if (_rect isNotEqualTo []) then {
   [_x,_rect] call _place;_x ctrlSetText toUpper _action;_x ctrlSetFont "RobotoCondensedBold";
   _x ctrlSetFontHeight (safeZoneH*.022);_x ctrlSetTextColor [.04,.07,.09,1];_x ctrlSetBackgroundColor [.83,.87,.89,1];
  };
 };
} forEach allControls _display;
if (_phone) then {
 [_display displayCtrl 15301,[.07,.17,.50,.20]] call _place;
} else {
 { _x params ["_id","_r"];[_display displayCtrl _id,_r] call _place;} forEach [
 [15216,[.07,.16,.50,.035]],[15214,[.07,.205,.50,.115]],
 [15215,[.07,.325,.50,.045]],[15217,[.30,.665,.13,.035]],[15218,[.44,.665,.13,.035]]];
};
true
