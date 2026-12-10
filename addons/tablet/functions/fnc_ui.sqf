#include "..\script_component.hpp"
disableSerialization;
params [["_mode","build"],["_page",""]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d) exitWith {};
if (_mode == "build") then {_page = ["home","branch"] select (fieldlink_tablet_role == "");};
if (_page == "") then {_page = _d getVariable ["page","home"];};
if (fieldlink_tablet_role == "" && {!(_page in ["branch","login","restore"])}) then {_page = "branch";};
if (!(_page in ["branch","login","restore"]) && {!(_page in (fieldlink_tablet_access select 3))}) exitWith {["status","Permissions missing. Your leader must assign access."] call fieldlink_fnc_tablet_web;};
if (_mode == "page" && {_page == (_d getVariable ["page",""])}) exitWith {};
if (_page != "bft") then {_d setVariable ["opsPreviewDraft",-1]; _d setVariable ["opsEdit",false]; _d setVariable ["opsSelect",false]; _d setVariable ["opsPreview",[]];};
if (_page != "bft") then {_d setVariable ["supportPicking",false];_d setVariable ["orderPicking",false]; _d setVariable ["drawOrder",false]; _d setVariable ["drawTool","pan"];};
_d setVariable ["drawStroke",[]];
["stop"] call fieldlink_fnc_tablet_camera;
_d setVariable ["cameraRequested",""];
_d setVariable ["uavPending",[]];
["save",_d] call fieldlink_fnc_tablet_view;
{ctrlDelete _x;} forEach allControls _d;
_d setVariable ["webStatus",""]; _d setVariable ["markerControls",[]];
_d setVariable ["page",_page]; _d setVariable ["busy",false];
private _h = safeZoneH*.94; private _w = _h*(pixelW/pixelH)*4/3;
if (_w > safeZoneW*.94) then {_w = safeZoneW*.94; _h = _w/(pixelW/pixelH)*3/4;};
private _left = safeZoneX+(safeZoneW-_w)/2; private _top = safeZoneY+(safeZoneH-_h)/2;
_d setVariable ["rect",[_left,_top,_w,_h]];
private _make = {
 params ["_class","_id","_text","_x","_y","_cw","_ch",["_font",.021]];
 private _c = _d ctrlCreate [_class,_id];
 _c ctrlSetPosition [_left+_x*_w,_top+_y*_h,_cw*_w,_ch*_h];
 _c ctrlSetText _text;
 if (!(_class in ["RscPicture","RscMapControl","fieldlink_tablet_topo"])) then {
  _c ctrlSetFont "RobotoCondensed"; _c ctrlSetFontHeight (_h*_font); _c ctrlSetTextColor [.92,.91,.79,1];
 };
 _c ctrlCommit 0; _c
};
["RscPicture",17801,"\z\fieldlink\addons\tablet\ui\tablet.paa",0,0,1,1] call _make;
// Physical keys map to the artwork, independently of keyboard controls.
for "_i" from 0 to 5 do {
 private _b = ["fieldlink_tablet_key",-1,"",.243+_i*.057,.881,.047,.045] call _make;
 private _app = (fieldlink_tablet_prefs select 0) select _i;
 _b ctrlSetTooltip format ["F%1: %2",_i+1,toUpper _app]; _b setVariable ["app",_app]; _b setVariable ["keySlot",_i];
 _b ctrlEnable (!(_page in ["branch","login","restore"]));
 _b ctrlAddEventHandler ["ButtonClick",{["page",(_this select 0) getVariable "app"] call fieldlink_fnc_tablet_action;}];
};
{
 _x params ["_xpos","_mode","_tip"];
 private _b = ["fieldlink_tablet_key",-1,"",_xpos,.881,.047,.045] call _make;
 _b ctrlSetTooltip _tip; _b setVariable ["action",[_mode,""]];
 _b ctrlAddEventHandler ["ButtonClick",{((_this select 0) getVariable "action") call fieldlink_fnc_tablet_action;}];
} forEach [[.599,"zoomOut","Zoom out"],[.644,"zoomIn","Zoom in"],[.705,"close","Close tablet"]];
// HTML owns screen controls; native map remains above a separate browser header/footer.
if (_page == "bft") then {
 ["create",[17850,[_left+_w*.113,_top+_h*.13,_w*.774,_h*.083],"bft"]] call fieldlink_fnc_tablet_web;
  private _m = [( ["RscMapControl","fieldlink_tablet_topo"] select (fieldlink_tablet_prefs select 5)),17810,"",.113,.22,.774,.50] call _make;
  _m ctrlMapSetPosition [_left+_w*.113,_top+_h*.22,_w*.774,_h*.50];
  _m ctrlAddEventHandler ["Draw",{_this call fieldlink_fnc_tablet_draw;}];
  _m ctrlAddEventHandler ["MouseMoving",{params ["_m","_x","_y"]; _m setVariable ["cursor",_m ctrlMapScreenToWorld [_x,_y]]; if ((ctrlParent _m) getVariable ["opsSelect",false]) then {["move",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,opsLocal);} else {["move",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal);};}];
  _m ctrlAddEventHandler ["MouseButtonDblClick",{params ["_m","_b","_x","_y"]; if ((ctrlParent _m) getVariable ["opsSelect",false]) exitWith {true}; if ((ctrlParent _m) getVariable ["supportPicking",false]) exitWith {if (_b == 0) then {["simpleDoubleClick"] call FIELDLINK_FUNC(tablet,supportLocal);}; true}; if (((ctrlParent _m) getVariable ["drawTool","pan"]) != "pan") exitWith {true}; if (_b == 0) then {if ((ctrlParent _m) getVariable ["orderPicking",false]) then {private _p = _m ctrlMapScreenToWorld [_x,_y]; _p set [2,0]; ["picked",_p] call FIELDLINK_FUNC(tablet,orderLocal);} else {["new",_m ctrlMapScreenToWorld [_x,_y],[_x,_y]] call fieldlink_fnc_tablet_marker;};}; true}];
  _m ctrlAddEventHandler ["MouseButtonDown",{
   params ["_m","_b","_x","_y"]; if (_b != 0) exitWith {false};
   if ((ctrlParent _m) getVariable ["opsSelect",false]) exitWith {["down",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,opsLocal); true}; if ((ctrlParent _m) getVariable ["supportPicking",false]) exitWith {["mapClick",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,supportLocal); true};
   if (((ctrlParent _m) getVariable ["drawTool","pan"]) != "pan") exitWith {["down",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal); true};
   private _id = -1; private _best = 24*24;
   {
    private _sp = _m ctrlMapWorldToScreen (_x select 2);
    if (count _sp == 2) then {
     private _dx = ((_sp select 0)-(_this select 2))/pixelW; private _dy = ((_sp select 1)-(_this select 3))/pixelH;
     private _dist = _dx*_dx+_dy*_dy; if (_dist < _best) then {_best = _dist; _id = _x select 0;};
    };
   } forEach (fieldlink_tablet_data select 1);
   (ctrlParent _m) setVariable ["selected",_id]; false
  }];
 _m ctrlAddEventHandler ["MouseButtonUp",{params ["_m","_b","_x","_y"]; if (_b == 0) then {if ((ctrlParent _m) getVariable ["opsSelect",false]) then {["up",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,opsLocal);} else {["up",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal);};};}];
 _m ctrlAddEventHandler ["MouseExit",{(ctrlParent (_this select 0)) setVariable ["drawStroke",[]]; (ctrlParent (_this select 0)) setVariable ["opsAnchor",[]];}];
 ["drawingSync",[fieldlink_tablet_drawingsClient apply {_x select 0}]] call FIELDLINK_FUNC(tablet,request);
 ["create",[17851,[_left+_w*.113,_top+_h*.725,_w*.774,_h*.11],"footer"]] call fieldlink_fnc_tablet_web;
 ["restore",_d] call fieldlink_fnc_tablet_view;
} else {if (_page == "cameras") then {
 ["create",[17851,[_left+_w*.113,_top+_h*.13,_w*.774,_h*.083],"cameraheader"]] call fieldlink_fnc_tablet_web;
 ["create",[17850,[_left+_w*.113,_top+_h*.24,_w*.27,_h*.59],"cameras"]] call fieldlink_fnc_tablet_web;
} else {
 ["create",[17850,[_left+_w*.113,_top+_h*.13,_w*.774,_h*.705],_page]] call fieldlink_fnc_tablet_web;
};};

if (_page == "cameras") then {
 ["RscText",17861,"Select a squad camera",.40,.24,.48,.05] call _make;
 ["RscText",17862,"Select a squad camera",.40,.44,.48,.05] call _make;
 private _feed = ["RscPicture",17860,"",.40,.30,.48,.46] call _make;
 _feed ctrlShow false;
};
