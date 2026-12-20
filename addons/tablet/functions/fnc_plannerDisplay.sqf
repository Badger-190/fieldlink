#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_d"];
if (_mode == "unload") exitWith {
 private _attribute = _d getVariable ["attribute",controlNull];
 if (!isNull _attribute && {_d getVariable ["useInModule",false]}) then {_attribute setVariable ["plan",str [1,worldName,fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]]];};
 {missionNamespace setVariable [_x select 0,_x select 1];} forEach (_d getVariable ["backup",[]]);
 uiNamespace setVariable ["fieldlink_tablet_display",uiNamespace getVariable ["fieldlink_plannerParent",displayNull]];
};
_d setVariable ["planner",true];_d setVariable ["page","bft"];_d setVariable ["opsEdit",true];
_d setVariable ["attribute",uiNamespace getVariable ["fieldlink_plannerAttribute",controlNull]];
private _backup = [];
{
 _x params ["_name","_default"];
 if (_name in ["fieldlink_tablet_opsDraft","fieldlink_tablet_opsDraftLoaded","fieldlink_tablet_opsSelection","fieldlink_tablet_debrief"]) then {_backup pushBack [_name,missionNamespace getVariable [_name,_default]];};
 missionNamespace setVariable [_name,missionNamespace getVariable [_name,_default]];
} forEach [["fieldlink_tablet_opsDraft",["",[],[],[]]],["fieldlink_tablet_opsDraftLoaded",false],["fieldlink_tablet_opsSelection",["","manual",0]],["fieldlink_tablet_opsCache",createHashMap],["fieldlink_tablet_opsState",[]],["fieldlink_tablet_role",""],["fieldlink_tablet_access",["","","",[],""]],["fieldlink_tablet_debrief",false]];
_d setVariable ["backup",_backup];
fieldlink_tablet_opsDraft = ["",[],[],[]];fieldlink_tablet_opsDraftLoaded = true;
fieldlink_tablet_opsSelection = ["","manual",0];fieldlink_tablet_debrief = false;
private _source = uiNamespace getVariable ["fieldlink_plannerSource",[]];
if ([_source] call FIELDLINK_FUNC(tablet,plannerValidate)) then {fieldlink_tablet_opsDraft = _source select 2;_d setVariable ["phaseIds",_source select 3];};
_d setVariable ["clean",str [fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]]];
_d setVariable ["audience",if (is3DEN) then {"WEST"} else {str side group player}];
uiNamespace setVariable ["fieldlink_tablet_display",_d];
if (isNil "fieldlink_tablet_browserAction") then {fieldlink_tablet_browserAction = compileFinal "params ['_control','_action']; _control ctrlWebBrowserAction _action";};
private _m = _d ctrlCreate ["fieldlink_tablet_satellite",17810];
private _rect = [safeZoneX,safeZoneY,safeZoneW*.72,safeZoneH];
_m ctrlSetPosition _rect;_m ctrlMapSetPosition _rect;_m ctrlCommit 0;
_d setVariable ["rect",[safeZoneX,safeZoneY,safeZoneW,safeZoneH]];_d setVariable ["mapControl",_m];_d setVariable ["mapControls",[_m]];
_m ctrlMapAnimAdd [0,.3,[worldSize/2,worldSize/2]];ctrlMapAnimCommit _m;
_m ctrlAddEventHandler ["Draw",{
 _this call FIELDLINK_FUNC(tablet,opsDraw);
 private _m = _this select 0;private _s = (ctrlParent _m) getVariable ["drawStroke",[]];
 if (count _s >= 3) then {private _points = _s select 1;private _colors = [[1,.8,.2,1],[1,.2,.2,1],[.2,.55,1,1],[.2,.9,.35,1],[1,1,1,1],[1,.5,.1,1],[.8,.4,1,1],[.05,.05,.05,1]];for "_i" from 1 to (count _points-1) do {_m drawLine [_points select (_i-1),_points select _i,_colors select (_s select 2),5];};};
 }];
_m ctrlAddEventHandler ["MouseMoving",{params ["_m","_x","_y"];_m setVariable ["cursor",_m ctrlMapScreenToWorld [_x,_y]];if (["move",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,markerTransform)) exitWith {};if (!((ctrlParent _m) getVariable ["opsSelect",false])) then {["move",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal);};}];
_m ctrlAddEventHandler ["MouseButtonDown",{
 params ["_m","_b","_x","_y","_shift","_ctrl","_alt"];if (_b != 0 || {!((ctrlParent _m) getVariable ["opsEdit",false])}) exitWith {false};
 if ((ctrlParent _m) getVariable ["opsSelect",false]) exitWith {["down",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,opsLocal);true};
 if (((ctrlParent _m) getVariable ["drawTool","pan"]) != "pan") exitWith {["down",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal);true};
 ["down",[_m,_x,_y,_shift,_ctrl,_alt]] call FIELDLINK_FUNC(tablet,markerTransform)
}];
_m ctrlAddEventHandler ["MouseButtonUp",{params ["_m","_b","_x","_y"];if (_b == 0) then {if (!(["up",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,markerTransform)) && {!((ctrlParent _m) getVariable ["opsSelect",false])}) then {["up",[_m,_x,_y]] call FIELDLINK_FUNC(tablet,drawingLocal);};["state"] call FIELDLINK_FUNC(tablet,planner);};}];
_m ctrlAddEventHandler ["MouseButtonDblClick",{params ["_m","_b","_x","_y"];private _d = ctrlParent _m;if (_b == 0 && {_d getVariable ["opsEdit",false]} && {!(_d getVariable ["opsSelect",false])} && {(_d getVariable ["drawTool","pan"]) == "pan"}) then {["new",_m ctrlMapScreenToWorld [_x,_y],[_x,_y]] call FIELDLINK_FUNC(tablet,marker);};true}];
_d displayAddEventHandler ["KeyDown",{
 params ["_d","_key","_shift","_ctrl","_alt"];
 if (_d getVariable ["publishing",false] && {_key != 1}) exitWith {false};
 if (_key == 1) exitWith {["close"] call FIELDLINK_FUNC(tablet,planner);true};
 private _handled = false;
 {private _entry = [FIELDLINK_NAME,_x select 0] call CBA_fnc_getKeybind;if (!isNil "_entry" && {[_key,[_shift,_ctrl,_alt],_entry select 8] call FIELDLINK_FUNC(tablet,markerKeyMatch)}) exitWith {_d setVariable ["markerKeyMode",_x select 1];_d setVariable ["markerHeldKey",_key];_handled = true;};} forEach [["markerRotate","rotate"],["markerResize","resize"]];_handled
}];
_d displayAddEventHandler ["KeyUp",{params ["_d","_key"];if (_key == (_d getVariable ["markerHeldKey",-1])) then {_d setVariable ["markerKeyMode",nil];_d setVariable ["markerHeldKey",-1];};false}];
private _c = _d ctrlCreate ["fieldlink_tablet_browser",17850];
_c ctrlSetPosition [safeZoneX+safeZoneW*.72,safeZoneY,safeZoneW*.28,safeZoneH];_c ctrlCommit 0;
private _pageEvent = "PageLoaded";private _dialogEvent = "JSDialog";
_c ctrlAddEventHandler [_pageEvent,{(_this select 0) setVariable ["ready",true];["state"] call FIELDLINK_FUNC(tablet,planner);}];
_c ctrlAddEventHandler [_dialogEvent,{
 params ["_c","_confirm","_message"];
 if (count _message < 32768) then {private _data = parseSimpleArray _message;[_c,_data] spawn {disableSerialization;params ["_c","_data"];uiSleep .001;if (!isNull _c && {count _data == 2} && {(_data select 0) isEqualType ""}) then {[_data select 0,_data select 1] call FIELDLINK_FUNC(tablet,planner);};};};true
}];
[_c,["OpenDataAsURL",loadFile "\z\fieldlink\addons\tablet\ui\planner.html"]] call fieldlink_tablet_browserAction;
["refresh"] call FIELDLINK_FUNC(tablet,planner);
