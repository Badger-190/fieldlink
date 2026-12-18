// Trusted provider: retain Fieldlink controls, state and authoritative actions.
disableSerialization;
params ["_d","_screen","_context"];
private _root = "\z\ib_halo\addons\main\ui\";
private _place = {
 params ["_c","_r"];
 _c ctrlSetPosition [safeZoneX+safeZoneW*(_r select 0),safeZoneY+safeZoneH*(_r select 1),safeZoneW*(_r select 2),safeZoneH*(_r select 3)];_c ctrlCommit 0;
};
if (_screen == "Tablet") exitWith {
 (_d displayCtrl 17801) ctrlSetText (_root+"tablet.paa");
 // Preserve native map/feed and F-key hit regions. The item supplies the HTML skin.
 true
};
if (_screen == "Programmer") exitWith {
 _context params ["_kind","_tab","_g","_w","_h"];
 private _newW=safeZoneW*.325;private _newH=safeZoneH*.79;
 _g ctrlSetPosition [safeZoneX+safeZoneW*.65,safeZoneY+safeZoneH*.11,_newW,_newH];_g ctrlCommit 0;
 {
  private _r=_x getVariable ["ib_halo_rect",ctrlPosition _x];_x setVariable ["ib_halo_rect",_r];
  private _picture=ctrlType _x == 0 && {(_x getVariable ["fieldlink_uiRole",""]) == "element:0"};
  if (_picture) then {
   _x ctrlSetText (_root+"programmer.paa");_x ctrlSetPosition [0,0,_newW,_newH];
  } else {
   // Expand the stock inner screen into the new, wider programming console.
   _x ctrlSetPosition [(((_r select 0)/_w-.205)/.59*.86+.07)*_newW,(((_r select 1)/_h-.17)/.72*.78+.12)*_newH,(_r select 2)/_w/.59*.86*_newW,(_r select 3)/_h/.72*.78*_newH];
   _x ctrlSetFont "RobotoCondensed";_x ctrlSetFontHeight (safeZoneH*.018);
   _x ctrlSetTextColor [.81,.94,.87,1];
   if (ctrlType _x in [1,16]) then {_x ctrlSetBackgroundColor [.10,.23,.24,.96];};
  };
  _x ctrlCommit 0;
 } forEach (_d getVariable ["programmerChildren",[]]);
 private _toggle=_d getVariable ["programmerToggle",controlNull];
 [_toggle,[.70,.915,.23,.04]] call _place;
 _toggle ctrlSetFontHeight (safeZoneH*.019);_toggle ctrlSetTextColor [.81,.94,.87,1];_toggle ctrlSetBackgroundColor [.05,.13,.16,.96];
 true
};
if (_screen == "SignalTool") exitWith {
 private _g=_d displayCtrl 15551;
 (_d displayCtrl 15558) ctrlSetText (_root+"signal.paa");
 // Rebuilt pages keep core map geometry, pointer input and device resizing.
 {
  if (ctrlType _x in [0,1,2,4,5,13,16]) then {
   if (ctrlIDC _x != 15558) then {
    _x ctrlSetTextColor [.75,.96,.89,1];
    if (ctrlType _x in [1,16]) then {_x ctrlSetBackgroundColor [.08,.22,.23,.96];};
   };
  };
 } forEach allControls _d;
 (_d displayCtrl 15900) ctrlSetText ("RECON / "+toUpper (_context param [1,"SIGNALS"]));
 true
};
if (!(_screen in ["SR","LR"]) || {_d getVariable ["ib_halo_radioBuilt",false]}) exitWith {true};
_d setVariable ["ib_halo_radioBuilt",true];
private _class=missionNamespace getVariable ["fieldlink_radios_selected",""];
private _style=getText (configFile >> "CfgWeapons" >> _class >> "ib_halo_style");
if (!(_style in ["odst","spartan","marine"])) then {_style="marine";};
[{format ["Fieldlink Halo example UI: %1 / %2",_style,_screen]}] call fieldlink_fnc_main_rptLog;
private _layouts=call compile preprocessFileLineNumbers "\z\ib_halo\addons\main\layouts.sqf";
private _data=_layouts get _style;
_data params ["_title","_accent","_panel","_screenRect","_entry","_ear","_speaker","_buttons"];
_d setVariable ["ib_halo_accent",_accent];
_d setVariable ["fieldlink_panelControls",[]];
_d setVariable ["fieldlink_panelBounds",[safeZoneX,safeZoneY,safeZoneW,safeZoneH]];
_d setVariable ["fieldlink_panelGrip",[0,0,0,0]];
_d setVariable ["fieldlink_panelOffset",[0,0]];_d setVariable ["fieldlink_panelDrag",[]];
private _relative={
 params ["_c","_r"];
 [_c,[(_panel select 0)+(_r select 0)*(_panel select 2),(_panel select 1)+(_r select 1)*(_panel select 3),(_r select 2)*(_panel select 2),(_r select 3)*(_panel select 3)]] call _place;
};
// The stock LR face omits CH +/-; expose the same validated actions in all variants.
private _existing=(allControls _d) apply {_x getVariable ["fieldlink_short_range_action",""]};
{
 private _action=_x select 0;
 if (!(_action in _existing)) then {
  private _c=_d ctrlCreate ["fieldlink_short_range_button",-1];
  _c setVariable ["fieldlink_short_range_action",_action];
  _c setVariable ["fieldlink_uiRole","action:"+_action];
  _c ctrlSetTooltip "Change pending channel; ENT applies";
  _c ctrlAddEventHandler ["MouseButtonDown",{params ["_c","_button"];[_c getVariable "fieldlink_short_range_action",_button] call fieldlink_fnc_short_range_action;true}];
 };
} forEach _buttons;
{
 private _c=_x;
 if ((_c getVariable ["fieldlink_uiRole",""]) == "frame") then {_c ctrlSetText (_root+_style+".paa");[_c,_panel] call _place;};
 private _action=_c getVariable ["fieldlink_short_range_action",""];
 if (_action != "") then {
  private _index=_buttons findIf {(_x select 0)==_action};
  if (_index >= 0) then {
   private _row=_buttons select _index;
   [_c,_row select 2] call _relative;_c ctrlSetText (_row select 1);
   _c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (safeZoneH*.019);
   _c ctrlSetTextColor [.86,.94,.90,1];_c ctrlSetBackgroundColor [.12,.20,.23,.97];
  };
 };
} forEach allControls _d;
{(_d displayCtrl _x) ctrlShow false;} forEach [15214,15216,15217,15218];
private _edit=_d displayCtrl 15215;
[_edit,_entry] call _relative;_edit ctrlSetFont "RobotoCondensedBold";_edit ctrlSetFontHeight (safeZoneH*.028);
_edit ctrlSetTextColor [.92,.98,.95,1];_edit ctrlSetBackgroundColor [.055,.13,.17,1];
private _titleCtrl=_d ctrlCreate ["RscText",88100];
[_titleCtrl,[.12,.075,.76,.06]] call _relative;
_titleCtrl ctrlSetText (_title+" / "+_screen);_titleCtrl ctrlSetFont "RobotoCondensedBold";
_titleCtrl ctrlSetFontHeight (safeZoneH*.024);_titleCtrl ctrlSetTextColor [.85,.94,.90,1];
private _readout=_d ctrlCreate ["RscStructuredText",88101];[_readout,_screenRect] call _relative;
{
 _x params ["_id","_action","_r"];
 private _c=_d ctrlCreate ["RscButton",_id];[_c,_r] call _relative;
 _c ctrlSetFont "RobotoCondensed";_c ctrlSetFontHeight (safeZoneH*.017);
 _c ctrlSetTextColor [.83,.94,.90,1];_c ctrlSetBackgroundColor [.10,.20,.23,1];
 _c setVariable ["ib_halo_action",_action];
 _c ctrlAddEventHandler ["ButtonClick",{[(_this select 0) getVariable "ib_halo_action",0] call fieldlink_fnc_short_range_action;}];
} forEach [[88102,"ear",_ear],[88103,"speaker",_speaker]];
[_d] call ib_halo_fnc_render;
private _handle=[{
 params ["_args","_handle"];private _d=_args select 0;
 if (isNull _d) exitWith {[_handle] call CBA_fnc_removePerFrameHandler;};
 [_d] call ib_halo_fnc_render;
},.1,[_d]] call CBA_fnc_addPerFrameHandler;
_d setVariable ["ib_halo_renderHandle",_handle];
true
