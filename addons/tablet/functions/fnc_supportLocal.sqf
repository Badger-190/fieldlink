#include "..\script_component.hpp"
disableSerialization;
params ["_mode",["_value",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {fieldlink_tablet_role == ""}) exitWith {};
if (_mode == "simpleDoubleClick") exitWith {
 private _draft = _d getVariable ["supportDraft",[]];
 if (_draft isEqualTo [] || {(_draft select 0) != "CAS"} || {fieldlink_tablet_supportState param [4,false]} || {count (_draft select 2) != 1}) exitWith {};
 ["calculate"] call FIELDLINK_FUNC(tablet,supportLocal);
 private _token = _d getVariable ["supportToken",""]; if (_token == "") then {_token = format ["%1:%2:%3",clientOwner,diag_tickTime,random 1e6]; _d setVariable ["supportToken",_token];};
 ["supportSend",_draft+[_token]] call FIELDLINK_FUNC(tablet,request);
 _d setVariable ["supportPicking",false]; ["page","support"] call FIELDLINK_FUNC(tablet,ui);
};
if (_mode == "specialty") exitWith {["supportSpecialty",_value] call FIELDLINK_FUNC(tablet,request);};
if (_mode == "update") exitWith {
 if (count _value != 3) exitWith {};
 private _details = (_value select 2) apply {if (_x isEqualType [] && {count _x <= 500}) then {toString _x} else {""}};
 ["supportUpdate",[_value select 0,_value select 1,_details]] call FIELDLINK_FUNC(tablet,request);
};
if (_mode == "open") exitWith {_d setVariable ["supportOpen",_value]; ["page","support"] call FIELDLINK_FUNC(tablet,ui); ["support"] call FIELDLINK_FUNC(tablet,web);};
if (_mode == "markers") exitWith {
 if (_value in fieldlink_tablet_supportMarkers) then {fieldlink_tablet_supportMarkers = fieldlink_tablet_supportMarkers-[_value];} else {fieldlink_tablet_supportMarkers pushBack _value;};
 ["support"] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "locate") exitWith {
 private _rows = fieldlink_tablet_supportClient select {(_x select 0) == _value};
 if (_rows isEqualTo []) exitWith {};
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
 uiNamespace setVariable ["fieldlink_tablet_view",[worldName,.05,(_rows select 0 select 7) select 0]]; ["restore",_d] call FIELDLINK_FUNC(tablet,view);
};
if (_mode in ["draft","pick","current","send"]) exitWith {
 if (!(_value isEqualType []) || {count _value != 4}) exitWith {};
 _value params ["_type","_provider","_points","_encoded"];
 if (!(_encoded isEqualType []) || {count _encoded > 50}) exitWith {};
 private _fields = []; private _valid = true;
 {if (!(_x isEqualType []) || {count _x != 2} || {!((_x select 1) isEqualType [])} || {count (_x select 1) > 500} || {((_x select 1) findIf {!(_x isEqualType 0) || {_x < 0} || {_x > 1114111} || {_x != floor _x}}) >= 0}) exitWith {_valid = false;}; _fields pushBack [_x select 0,toString (_x select 1)];} forEach _encoded;
 if (!_valid) exitWith {};
 private _old = _d getVariable ["supportDraft",[]];
 if (_old isNotEqualTo [] && {(_old select 0) != _type}) then {_d setVariable ["supportAuto",[]];};
 private _draft = [_type,_provider,_points,_fields]; _d setVariable ["supportDraft",_draft];
 if (_mode == "pick") exitWith {
  private _labels = if (_type == "Transport") then {["Pickup","Drop-off"]} else {if (_type == "CAS" && {fieldlink_tablet_supportState param [4,false]}) then {["IP/BP","Target","Egress"]} else {[if (_type == "Medevac") then {"Pickup"} else {"Target / delivery"}]}};
  _d setVariable ["supportPointLabels",_labels]; _d setVariable ["supportPointIndex",0]; _d setVariable ["supportPicking",true];
  ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
 };
 if (_mode == "current") exitWith {_draft set [2,[getPosATL player]]; ["calculate"] call FIELDLINK_FUNC(tablet,supportLocal); ["supportReset"] call FIELDLINK_FUNC(tablet,web);};
 if (_mode == "send") then {
  private _token = _d getVariable ["supportToken",""]; if (_token == "") then {_token = format ["%1:%2:%3",clientOwner,diag_tickTime,random 1e6]; _d setVariable ["supportToken",_token];};
  ["supportSend",_draft+[_token]] call FIELDLINK_FUNC(tablet,request);
 };
};
if (_mode == "cancelPick") exitWith {_d setVariable ["supportPicking",false]; ["page","support"] call FIELDLINK_FUNC(tablet,ui);};
if (_mode == "mapClick") exitWith {
 _value params ["_m","_sx","_sy"];
 private _draft = _d getVariable ["supportDraft",[]]; if (_draft isEqualTo []) exitWith {};
 private _points = _draft select 2; private _index = _d getVariable ["supportPointIndex",0];
 private _near = -1;
 {if (count _x == 3) then {private _sp = _m ctrlMapWorldToScreen _x; if (count _sp == 2 && {abs ((_sp select 0)-_sx) < 18*pixelW} && {abs ((_sp select 1)-_sy) < 18*pixelH}) then {_near = _forEachIndex;};};} forEach _points;
 if (_near >= 0 && {!(_d getVariable ["supportMoving",false])}) exitWith {_d setVariable ["supportPointIndex",_near]; _d setVariable ["supportMoving",true]; ["status","Click the new position for "+((_d getVariable ["supportPointLabels",[]]) select _near)] call FIELDLINK_FUNC(tablet,web);};
 private _p = _m ctrlMapScreenToWorld [_sx,_sy]; _p set [2,0];
 _points set [_index,_p];
 _d setVariable ["supportMoving",false]; _d setVariable ["supportPointIndex",(_index+1) min ((count (_d getVariable ["supportPointLabels",[]]))-1)];
 ["status","Location placed. Click a dot then a new position to move it. Confirm when ready."] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "confirm") exitWith {
 private _draft = _d getVariable ["supportDraft",[]];
 if (_draft isEqualTo [] || {count (_draft select 2) != count (_d getVariable ["supportPointLabels",[]])} || {((_draft select 2) findIf {isNil {_x} || {!(_x isEqualType [])} || {count _x != 3}}) >= 0}) exitWith {["status","Place all labeled locations first."] call FIELDLINK_FUNC(tablet,web);};
 ["calculate"] call FIELDLINK_FUNC(tablet,supportLocal);
 _d setVariable ["supportPicking",false]; ["page","support"] call FIELDLINK_FUNC(tablet,ui);
};
if (_mode == "calculate") then {
 private _draft = _d getVariable ["supportDraft",[]]; if (_draft isEqualTo [] || {(_draft select 2) isEqualTo []}) exitWith {};
 private _points = _draft select 2; private _fields = _draft select 3;
 private _set = {params ["_key","_value"]; private _i = _fields findIf {(_x select 0) == _key}; if (_i < 0) then {_fields pushBack [_key,_value];} else {_fields set [_i,[_key,_value]];};};
 private _target = _points select (if ((_draft select 0) == "CAS" && {count _points == 3}) then {1} else {0});
 ["grid",[_target,10] call FIELDLINK_FUNC(tablet,grid)] call _set;
 ["friendlyGrid",[getPosATL player,10] call FIELDLINK_FUNC(tablet,grid)] call _set;
 ["observerCallsign",groupId group player] call _set;
 private _pilots = (fieldlink_tablet_supportState param [1,[]]) select {(_x select 0) == (_draft select 1)};
 if (_pilots isNotEqualTo []) then {["pilotCallsign",_pilots select 0 select 2] call _set;};
 private _auto = [["elevation",str round getTerrainHeightASL _target],["laserLine",str round (player getDir _target)]];
 if (count _points == 3) then {
  _auto pushBack ["heading",str round ((_points select 0) getDir _target)];
  private _dist = (_points select 0) distance2D _target;
  _auto pushBack ["distance",str _dist];
  ["egress",[(_points select 2),10] call FIELDLINK_FUNC(tablet,grid)] call _set;
 };
 _d setVariable ["supportAuto",_auto];
};
