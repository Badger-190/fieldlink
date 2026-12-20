#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_v",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
private _bfc = fieldlink_tablet_role == "Battlefield Commander" || {_d getVariable ["planner",false]};
if (_mode == "tick" && {_d getVariable ["planner",false]}) exitWith {};
if (_mode == "state" && {_d getVariable ["planner",false]}) exitWith {["state"] call FIELDLINK_FUNC(tablet,planner);};
if (_mode == "tick") exitWith {
 if (fieldlink_tablet_opsSide != str side group player) then {
  fieldlink_tablet_opsSide = str side group player; fieldlink_tablet_opsState = []; fieldlink_tablet_opsCache = createHashMap;
  fieldlink_tablet_opsSelection = ["","manual",0]; fieldlink_tablet_opsDraft = ["",[],[],[]]; fieldlink_tablet_opsDraftLoaded = false;
 };
 if (!_bfc) then {fieldlink_tablet_opsDraft = ["",[],[],[]]; fieldlink_tablet_opsDraftLoaded = false; if (!isNull _d) then {_d setVariable ["opsEdit",false];};};
 private _sel = fieldlink_tablet_opsSelection;
 if ((_sel select 1) == "auto") then {
  private _cache = fieldlink_tablet_opsCache getOrDefault [_sel select 0,[]];
  if (_cache isNotEqualTo [] && {(_sel select 2) < count (_cache select 1 select 3)}) then {
   private _p = getPosATL player;
   private _inside = [];
   {if (["inside",_x select 2,_p] call FIELDLINK_FUNC(tablet,opsArea)) then {_inside pushBack _forEachIndex;};} forEach (_cache select 1 select 3);
   if (!alive player || {fieldlink_tablet_opsLife != player}) then {uiNamespace setVariable ["fieldlink_opsWaitForExit",true];uiNamespace setVariable ["fieldlink_opsRespawnAreas",+_inside];};
   private _wait = uiNamespace getVariable ["fieldlink_opsWaitForExit",false];
   private _respawnAreas = uiNamespace getVariable ["fieldlink_opsRespawnAreas",[]];
   if (_wait && {alive player} && {(_inside findIf {_x in _respawnAreas}) < 0}) then {_wait = false;uiNamespace setVariable ["fieldlink_opsWaitForExit",false];};
   private _next = [_sel select 2,fieldlink_tablet_opsArmed,_inside,alive player && {!_wait},fieldlink_tablet_opsLife == player,count (_cache select 1 select 3)] call FIELDLINK_FUNC(tablet,opsAdvance);
   _sel set [2,_next select 0]; fieldlink_tablet_opsArmed = _next select 1;
  };
 };
 fieldlink_tablet_opsLife = player;
};
if (isNull _d) exitWith {};
if (_mode == "state") exitWith {
 ["ops",[fieldlink_tablet_opsState,fieldlink_tablet_opsDraft,fieldlink_tablet_opsDraftLoaded,fieldlink_tablet_opsSelection,_d getVariable ["opsEdit",false],_d getVariable ["opsPoints",[]],_d getVariable ["opsSelect",false],fieldlink_tablet_opsBusy,fieldlink_tablet_opsDraftRevision,(str fieldlink_tablet_opsDraft) == fieldlink_tablet_opsSavedSignature,[_d getVariable ["opsClosed",false],_d getVariable ["opsPoint",-1],_d getVariable ["opsValid",false],_d getVariable ["opsEditingPhase",-1]],_d getVariable ["opsMarker",-1],_d getVariable ["markerTool","select"]]] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "editor") exitWith {
 if (!_bfc || {!fieldlink_tablet_opsDraftLoaded}) exitWith {};
 _d setVariable ["opsPoints",[]]; _d setVariable ["opsClosed",false]; _d setVariable ["opsPoint",-1]; _d setVariable ["opsValid",false];
 _d setVariable ["opsMarker",-1]; _d setVariable ["opsPreviewDraft",-1]; _d setVariable ["opsEdit",true]; _d setVariable ["opsSelect",false]; _d setVariable ["opsPreview",[]];
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui); ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "back") exitWith {_d setVariable ["opsPoints",[]]; _d setVariable ["opsClosed",false]; _d setVariable ["opsPoint",-1];_d setVariable ["opsReturnDraft",(_d getVariable ["opsEdit",false]) || {(_d getVariable ["opsPreviewDraft",-1]) >= 0}]; _d setVariable ["opsEdit",false]; _d setVariable ["opsSelect",false]; _d setVariable ["opsPreview",[]]; ["page","opboard"] call FIELDLINK_FUNC(tablet,ui);};
if (_mode == "previewDraft") exitWith {
 if (!_bfc || {!(_v isEqualType 0)} || {_v < 0 || {_v >= count (fieldlink_tablet_opsDraft select 3)}}) exitWith {};
 _d setVariable ["opsEdit",false]; _d setVariable ["opsPreviewDraft",_v];
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
 private _r = fieldlink_tablet_opsDraft select 3 select _v select 2; private _m = _d getVariable ["mapControl",controlNull];
 _m ctrlMapAnimAdd [.1,(["span",_r] call FIELDLINK_FUNC(tablet,opsArea))/worldSize*1.4,(["center",_r] call FIELDLINK_FUNC(tablet,opsArea))]; ctrlMapAnimCommit _m;
 ["status",fieldlink_tablet_opsDraft select 3 select _v select 1] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "editArea") exitWith {
 if (!_bfc || {!(_v isEqualType 0)} || {_v < 0 || {_v >= count (fieldlink_tablet_opsDraft select 3)}}) exitWith {};
 ["editor"] call FIELDLINK_FUNC(tablet,opsLocal); ["select"] call FIELDLINK_FUNC(tablet,opsLocal);
 private _points = ["points",fieldlink_tablet_opsDraft select 3 select _v select 2] call FIELDLINK_FUNC(tablet,opsArea);
 _d setVariable ["opsEditingPhase",_v]; _d setVariable ["opsPoints",_points]; _d setVariable ["opsClosed",true]; _d setVariable ["opsValid",true];
 private _map = _d getVariable ["mapControl",controlNull];
 _map ctrlMapAnimAdd [.1,(["span",_points] call FIELDLINK_FUNC(tablet,opsArea))/worldSize*1.4,["center",_points] call FIELDLINK_FUNC(tablet,opsArea)]; ctrlMapAnimCommit _map;
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "new") exitWith {if (_bfc) then {fieldlink_tablet_opsDraft = ["",[],[],[]]; fieldlink_tablet_opsDraftLoaded = true; ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};};
if (_mode == "loadDraft") exitWith {if (_bfc) then {["planGet",[str side group player+":"+getPlayerUID player,true]] call FIELDLINK_FUNC(tablet,request);};};
if (_mode in ["phaseUp","phaseRemove"]) exitWith {
 if (_bfc && {_v isEqualType 0} && {_v >= 0 && {_v < count (fieldlink_tablet_opsDraft select 3)}}) then {
  private _phases = fieldlink_tablet_opsDraft select 3;
  if (_mode == "phaseRemove") then {_phases deleteAt _v;} else {if (_v > 0) then {private _p = _phases deleteAt _v; _phases insert [_v-1,[_p]];};};
 };
};
if (_mode == "meta") exitWith {
 if (_bfc && {_v isEqualType []} && {count _v == 3}) then {
  _v params ["_name","_i","_phase"]; private _candidate = parseSimpleArray str fieldlink_tablet_opsDraft;
  _candidate set [0,_name];
  if (_i isEqualType 0 && {_i >= 0 && {_i < count (_candidate select 3)}}) then {(_candidate select 3) set [_i,_phase];};
  if ([_candidate,worldSize] call FIELDLINK_FUNC(tablet,opsValidate)) then {fieldlink_tablet_opsDraft = _candidate;};
 };
};
if (_mode == "save") exitWith {
 if (!_bfc || {fieldlink_tablet_opsBusy} || {!fieldlink_tablet_opsDraftLoaded}) exitWith {};
 private _text = str fieldlink_tablet_opsDraft; private _token = format ["%1:%2",diag_tickTime,random 1e6];
 fieldlink_tablet_opsUpload = [_token,_text]; fieldlink_tablet_opsBusy = true; ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
 [_text,_token,fieldlink_tablet_opsDraftRevision,player] spawn {
  params ["_text","_token","_revision","_person"]; private _total = ceil (count _text/6000);
  for "_i" from 0 to (_total-1) do {
   if (player != _person || {fieldlink_tablet_role != "Battlefield Commander"}) exitWith {};
   ["planUpload",[_token,_i,_total,_text select [_i*6000,6000],_revision]] call FIELDLINK_FUNC(tablet,request); uiSleep .2;
  };
  uiSleep 5; if (fieldlink_tablet_opsBusy) then {fieldlink_tablet_opsBusy = false; ["status","No save confirmation. Reload the private draft before publishing."] call FIELDLINK_FUNC(tablet,web); ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
 };
};
if (_mode == "publish") exitWith {if ((str fieldlink_tablet_opsDraft) != fieldlink_tablet_opsSavedSignature) exitWith {["status","Save the current private draft before publishing."] call FIELDLINK_FUNC(tablet,web);}; if (_bfc && {!fieldlink_tablet_opsBusy}) then {["planPublish",[fieldlink_tablet_opsDraftRevision]] call FIELDLINK_FUNC(tablet,request);};};
if (_mode == "phase") exitWith {if (_bfc) then {["planPhase",_v] call FIELDLINK_FUNC(tablet,request);};};
if (_mode == "announce") exitWith {if (_bfc && {_v isEqualType []} && {count _v == 2}) then {["announce",_v+[format ["%1:%2",diag_tickTime,random 1e6]]] call FIELDLINK_FUNC(tablet,request);};};
if (_mode == "ack") exitWith {["announceAck",[_v]] call FIELDLINK_FUNC(tablet,request);};
if (_mode in ["show","preview"]) exitWith {_d setVariable ["opsPreviewDraft",-1];
 if (!(_v isEqualType []) || {count _v != 3} || {!((_v select 1) in ["manual","all","auto","command"])}) exitWith {};
 private _state = fieldlink_tablet_opsState;
 if (count _state < 4) exitWith {};
 private _i = (_state select 3) findIf {(_x select 0) == (_v select 0)};
 if (_i < 0) exitWith {};
 private _entry = _state select 3 select _i;
 if (!((_v select 2) isEqualType 0) || {(_v select 2) < 0 || {(_v select 2) >= count (_entry select 5)}}) exitWith {};
 if (_mode == "show") then {uiNamespace setVariable ["fieldlink_opsWaitForExit",false];fieldlink_tablet_debrief = false;fieldlink_tablet_opsSelection = _v; fieldlink_tablet_opsArmed = false; fieldlink_tablet_opsLife = player;};
 _d setVariable ["opsEdit",false]; _d setVariable ["opsPreview",if (_mode == "preview") then {_v} else {[]}];
 _d setVariable ["opsLocate",_v];
 ["planGet",[_v select 0,false]] call FIELDLINK_FUNC(tablet,request);
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
};
if (_mode == "hide") exitWith {fieldlink_tablet_debrief = false;_d setVariable ["opsPreviewDraft",-1];fieldlink_tablet_opsSelection = ["","manual",0]; _d setVariable ["opsPreview",[]]; ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
if (_mode == "locate") exitWith {
 if (_v isEqualType [] && {count _v == 3}) then {["page","bft"] call FIELDLINK_FUNC(tablet,ui); uiNamespace setVariable ["fieldlink_tablet_view",[worldName,.08,_v]]; ["restore",_d] call FIELDLINK_FUNC(tablet,view);};
};
if (!(_d getVariable ["opsEdit",false]) || {!_bfc}) exitWith {};
if (_mode in ["deleteMarker","deselectMarker"]) exitWith {
 private _i = _d getVariable ["opsMarker",-1]; private _marks = fieldlink_tablet_opsDraft select 2;
 if (_i >= 0 && {_i < count _marks}) then {
  if (_mode == "deleteMarker") then {_marks deleteAt _i;};
 };
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);_d setVariable ["markerTool","select"];_d setVariable ["opsMarker",-1];["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "markerColor") exitWith {["color",_v] call FIELDLINK_FUNC(tablet,markerTransform);};
if (_mode == "markerTool") exitWith {if (_v in ["move","select"]) then {["tool",_v] call FIELDLINK_FUNC(tablet,markerTransform);["state"] call FIELDLINK_FUNC(tablet,opsLocal);};};
if (_mode == "select") exitWith {
 _d setVariable ["opsSelect",true]; _d setVariable ["drawTool","pan"];
 _d setVariable ["opsPoints",[]]; _d setVariable ["opsClosed",false]; _d setVariable ["opsPoint",-1]; _d setVariable ["opsValid",false]; _d setVariable ["opsEditingPhase",-1];
 ["status",format ["Place phase %1: click corners, then click Start to close. Up to 128 points. Confirm keeps BFT open.",count (fieldlink_tablet_opsDraft select 3)+1]] call FIELDLINK_FUNC(tablet,web);
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "completePlacement") exitWith {
 if ((_d getVariable ["opsPoints",[]]) isNotEqualTo []) exitWith {["status","Confirm this phase or clear its outline before completing placement."] call FIELDLINK_FUNC(tablet,web);};
 ["back"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "confirmArea") exitWith {
 if (!(_d getVariable ["opsSelect",false])) exitWith {};
 private _points = _d getVariable ["opsPoints",[]];
 if (!(_d getVariable ["opsClosed",false]) || {!( ["valid",_points] call FIELDLINK_FUNC(tablet,opsArea))}) exitWith {["status","Close a non-crossing outline with at least three points and one square meter of area."] call FIELDLINK_FUNC(tablet,web);};
 private _candidate = parseSimpleArray str fieldlink_tablet_opsDraft;
 private _index = _d getVariable ["opsEditingPhase",-1];
 if (_index >= 0 && {_index < count (_candidate select 3)}) then {(_candidate select 3 select _index) set [2,_points];} else {(_candidate select 3) pushBack ["Phase "+str (count (_candidate select 3)+1),"",_points];};
 if ([_candidate,worldSize] call FIELDLINK_FUNC(tablet,opsValidate)) then {
  fieldlink_tablet_opsDraft = _candidate; ["select"] call FIELDLINK_FUNC(tablet,opsLocal);
  ["status","Phase confirmed. Place the next outline, or choose Complete Phase Placement."] call FIELDLINK_FUNC(tablet,web);
 } else {["status","Phase could not be saved. Limit: 24 phases, 128 points per phase, within the map bounds."] call FIELDLINK_FUNC(tablet,web);};
};
if (_mode in ["undoPoint","deletePoint","clearArea","closeArea"]) exitWith {
 private _action = ["undo","delete","clear","close"] select (["undoPoint","deletePoint","clearArea","closeArea"] find _mode);
 private _state = [[_d getVariable ["opsPoints",[]],_d getVariable ["opsClosed",false],_d getVariable ["opsPoint",-1]],_action] call FIELDLINK_FUNC(tablet,opsSelection);
 _d setVariable ["opsPoints",_state select 0]; _d setVariable ["opsClosed",_state select 1]; _d setVariable ["opsPoint",_state select 2]; _d setVariable ["opsValid",["valid",_state select 0] call FIELDLINK_FUNC(tablet,opsArea)];
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "undo") exitWith {private _s = fieldlink_tablet_opsDraft select 1; if (_s isNotEqualTo []) then {_s deleteAt (count _s-1);};};
if (_mode == "undoMarker") exitWith {private _s = fieldlink_tablet_opsDraft select 2; if (_s isNotEqualTo []) then {_s deleteAt (count _s-1);};};
if (_mode == "marker") exitWith {
 private _m = [_v,worldSize] call FIELDLINK_FUNC(tablet,markerValidate);
 if (_m isNotEqualTo []) then {
  private _marks = fieldlink_tablet_opsDraft select 2;private _index = _m select 5;_m set [5,-1];_m set [6,0];
  if (_index >= 0 && {_index < count _marks}) then {_marks set [_index,_m];} else {if (count _marks < 96) then {_marks pushBack _m;};};
 };
};
if (_mode == "stroke") exitWith {if (count (fieldlink_tablet_opsDraft select 1) < 64) then {(fieldlink_tablet_opsDraft select 1) pushBack _v;} else {["status","Plan limit: 64 strokes."] call FIELDLINK_FUNC(tablet,web);};};
if (_mode == "down" && {_d getVariable ["opsSelect",false]}) then {
 _v params ["_map","_x","_y"];
 private _points = _d getVariable ["opsPoints",[]];
 // Hit radius in screen space remains usable at every map zoom level.
 private _hit = _points findIf {private _screen = _map ctrlMapWorldToScreen _x; count _screen == 2 && {abs ((_screen select 0)-(_v select 1)) < .012*safeZoneW} && {abs ((_screen select 1)-(_v select 2)) < .012*safeZoneH}};
 private _state = [[_points,_d getVariable ["opsClosed",false],_d getVariable ["opsPoint",-1]],"click",_map ctrlMapScreenToWorld [_x,_y],_hit] call FIELDLINK_FUNC(tablet,opsSelection);
 _d setVariable ["opsPoints",_state select 0]; _d setVariable ["opsClosed",_state select 1]; _d setVariable ["opsPoint",_state select 2];
 private _valid = ["valid",_state select 0] call FIELDLINK_FUNC(tablet,opsArea); _d setVariable ["opsValid",_valid];
 if ((_state select 1) && {!_valid}) then {["status","Invalid outline: edges cross, points overlap, or the area is too small. Move/delete a point or clear it."] call FIELDLINK_FUNC(tablet,web);} else {["status",format ["%1 / 128 points. Click the first point to close; select a point then click elsewhere to move it.",count (_state select 0)]] call FIELDLINK_FUNC(tablet,web);};
 ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
