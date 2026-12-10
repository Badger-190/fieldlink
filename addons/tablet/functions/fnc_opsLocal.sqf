#include "..\script_component.hpp"
disableSerialization;
params ["_mode",["_v",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
private _bfc = fieldlink_tablet_role == "Battlefield Commander";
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
   private _phase = _cache select 1 select 3 select (_sel select 2); private _r = _phase select 2; private _p = getPosATL player;
   private _inside = (_p select 0) >= (_r select 0) && {(_p select 0) <= (_r select 2)} && {(_p select 1) >= (_r select 1)} && {(_p select 1) <= (_r select 3)};
   private _next = [_sel select 2,fieldlink_tablet_opsArmed,_inside,alive player,fieldlink_tablet_opsLife == player,count (_cache select 1 select 3)] call FIELDLINK_FUNC(tablet,opsAdvance);
   _sel set [2,_next select 0]; fieldlink_tablet_opsArmed = _next select 1;
  };
 };
 fieldlink_tablet_opsLife = player;
};
if (isNull _d) exitWith {};
if (_mode == "state") exitWith {
 ["ops",[fieldlink_tablet_opsState,fieldlink_tablet_opsDraft,fieldlink_tablet_opsDraftLoaded,fieldlink_tablet_opsSelection,_d getVariable ["opsEdit",false],_d getVariable ["opsRect",[]],_d getVariable ["opsSelect",false],fieldlink_tablet_opsBusy,fieldlink_tablet_opsDraftRevision,(str fieldlink_tablet_opsDraft) == fieldlink_tablet_opsSavedSignature]] call FIELDLINK_FUNC(tablet,web);
};
if (_mode == "editor") exitWith {
 if (!_bfc || {!fieldlink_tablet_opsDraftLoaded}) exitWith {};
 _d setVariable ["opsPreviewDraft",-1]; _d setVariable ["opsEdit",true]; _d setVariable ["opsSelect",false]; _d setVariable ["opsPreview",[]];
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui); ["state"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "back") exitWith {_d setVariable ["opsReturnDraft",(_d getVariable ["opsEdit",false]) || {(_d getVariable ["opsPreviewDraft",-1]) >= 0}]; _d setVariable ["opsEdit",false]; _d setVariable ["opsSelect",false]; _d setVariable ["opsPreview",[]]; ["page","opboard"] call FIELDLINK_FUNC(tablet,ui);};
if (_mode == "previewDraft") exitWith {
 if (!_bfc || {!(_v isEqualType 0)} || {_v < 0 || {_v >= count (fieldlink_tablet_opsDraft select 3)}}) exitWith {};
 _d setVariable ["opsEdit",false]; _d setVariable ["opsPreviewDraft",_v];
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
 private _r = fieldlink_tablet_opsDraft select 3 select _v select 2; private _m = _d displayCtrl 17810;
 _m ctrlMapAnimAdd [.1,(((_r select 2)-(_r select 0)) max ((_r select 3)-(_r select 1)))/worldSize*1.4,[((_r select 0)+(_r select 2))/2,((_r select 1)+(_r select 3))/2]]; ctrlMapAnimCommit _m;
 ["status",fieldlink_tablet_opsDraft select 3 select _v select 1] call FIELDLINK_FUNC(tablet,web);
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
if (_mode == "platoonLinks") exitWith {if (_bfc) then {["commandPlatoon",_v] call FIELDLINK_FUNC(tablet,request);};};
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
 if (_mode == "show") then {fieldlink_tablet_opsSelection = _v; fieldlink_tablet_opsArmed = false; fieldlink_tablet_opsLife = player;};
 _d setVariable ["opsEdit",false]; _d setVariable ["opsPreview",if (_mode == "preview") then {_v} else {[]}];
 _d setVariable ["opsLocate",_v];
 ["planGet",[_v select 0,false]] call FIELDLINK_FUNC(tablet,request);
 ["page","bft"] call FIELDLINK_FUNC(tablet,ui);
};
if (_mode == "hide") exitWith {_d setVariable ["opsPreviewDraft",-1];fieldlink_tablet_opsSelection = ["","manual",0]; _d setVariable ["opsPreview",[]]; ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
if (_mode == "locate") exitWith {
 if (_v isEqualType [] && {count _v == 3}) then {["page","bft"] call FIELDLINK_FUNC(tablet,ui); uiNamespace setVariable ["fieldlink_tablet_view",[worldName,.08,_v]]; ["restore",_d] call FIELDLINK_FUNC(tablet,view);};
};
if (!(_d getVariable ["opsEdit",false]) || {!_bfc}) exitWith {};
if (_mode == "select") exitWith {_d setVariable ["opsSelect",true]; _d setVariable ["drawTool","pan"]; _d setVariable ["opsRect",[]]; ["state"] call FIELDLINK_FUNC(tablet,opsLocal);};
if (_mode == "undo") exitWith {private _s = fieldlink_tablet_opsDraft select 1; if (_s isNotEqualTo []) then {_s deleteAt (count _s-1);};};
if (_mode == "undoMarker") exitWith {private _s = fieldlink_tablet_opsDraft select 2; if (_s isNotEqualTo []) then {_s deleteAt (count _s-1);};};
if (_mode == "marker") exitWith {
 private _m = [_v,worldSize] call FIELDLINK_FUNC(tablet,markerValidate);
 if (_m isNotEqualTo [] && {count (fieldlink_tablet_opsDraft select 2) < 96}) then {(fieldlink_tablet_opsDraft select 2) pushBack (_m select [0,5]);};
};
if (_mode == "stroke") exitWith {if (count (fieldlink_tablet_opsDraft select 1) < 64) then {(fieldlink_tablet_opsDraft select 1) pushBack _v;} else {["status","Plan limit: 64 strokes."] call FIELDLINK_FUNC(tablet,web);};};
if (_mode in ["down","move","up"] && {_d getVariable ["opsSelect",false]}) then {
 _v params ["_m","_x","_y"]; private _p = _m ctrlMapScreenToWorld [_x,_y];
 if (_mode == "down") then {_d setVariable ["opsAnchor",_p];};
 private _a = _d getVariable ["opsAnchor",[]]; if (_a isEqualTo []) exitWith {};
 private _rect = [(_a select 0) min (_p select 0),(_a select 1) min (_p select 1),(_a select 0) max (_p select 0),(_a select 1) max (_p select 1)];
 _d setVariable ["opsRect",_rect];
 if (_mode == "up") then {
  _d setVariable ["opsAnchor",[]]; _d setVariable ["opsSelect",false];
  if ((_rect select 2)-(_rect select 0) >= 1 && {(_rect select 3)-(_rect select 1) >= 1} && {count (fieldlink_tablet_opsDraft select 3) < 24}) then {
   (fieldlink_tablet_opsDraft select 3) pushBack ["Phase "+str (count (fieldlink_tablet_opsDraft select 3)+1),"",_rect];
   ["back"] call FIELDLINK_FUNC(tablet,opsLocal);
  } else {["status","Select an area at least one meter across. Limit: 24 phases."] call FIELDLINK_FUNC(tablet,web);};
 };
};
