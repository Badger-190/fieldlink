#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_v",[]]];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {!(_d getVariable ["planner",false])}) exitWith {};
private _decode = {params ["_a"];if (!(_a isEqualType []) || {count _a > 3000} || {!(_a isEqualTypeAll 0)}) exitWith {""};toString _a};
private _file = { [1,worldName,fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]] };
private _dirty = (str [fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]]) != (_d getVariable ["clean",""]);
private _canPublish = !is3DEN && {!isNull getAssignedCuratorLogic player || {fieldlink_tablet_role == "Battlefield Commander"}};
if (_mode == "state") exitWith {
 (_d getVariable ["mapControl",controlNull]) setVariable ["opsClipKey",nil];
 private _c = _d displayCtrl 17850;if !(_c getVariable ["ready",false]) exitWith {};
 private _encode = {params ["_a"];if (_a isEqualType "") exitWith {"String.fromCodePoint(..."+str toArray _a+")"};if (_a isEqualType []) exitWith {"["+((_a apply {[_x] call _encode}) joinString ",")+"]"};if (_a isEqualType true) exitWith {["false","true"] select _a};str _a};
 private _state = [fieldlink_tablet_opsDraft,_d getVariable ["files",[]],_d getVariable ["operations",[]],_d getVariable ["status","Double-click the map for markers. Draw lines or select a phase area."],_dirty,_canPublish,_d getVariable ["target",""],_d getVariable ["audience","WEST"],_d getVariable ["filename",""],_d getVariable ["opsSelect",false],count (_d getVariable ["opsPoints",[]]),_d getVariable ["opsValid",false],_d getVariable ["opsClosed",false],_d getVariable ["opsMarker",-1],_d getVariable ["publishing",false],!isNull (_d getVariable ["attribute",controlNull]),_d getVariable ["imports",[]],_d getVariable ["prompt",false],_d getVariable ["opsPreviewDraft",-1],_d getVariable ["replacement",-1]];
 [_c,["ExecJS","window.Planner&&window.Planner.state("+([_state] call _encode)+");"]] call fieldlink_tablet_browserAction;
};
if (_d getVariable ["publishing",false] && {!(_mode in ["status","close","cancelClose","discardClose"])}) exitWith {};
if (_mode == "status") exitWith {_d setVariable ["status",_v];["state"] call FIELDLINK_FUNC(tablet,planner);};
if (_mode == "close") exitWith {
 if (_dirty || {(_d getVariable ["opsPoints",[]]) isNotEqualTo []} || {_d getVariable ["publishing",false]}) then {_d setVariable ["prompt",true];["state"] call FIELDLINK_FUNC(tablet,planner);} else {_d closeDisplay 2;};
};
if (_mode == "discardClose") exitWith {_d closeDisplay 2;};
if (_mode == "cancelClose") then {_d setVariable ["prompt",false];};
if (_mode == "useModule") exitWith {if ((_d getVariable ["opsPoints",[]]) isNotEqualTo []) exitWith {["status","Confirm or clear the unfinished outline before saving the module draft."] call FIELDLINK_FUNC(tablet,planner);};_d setVariable ["useInModule",true];_d closeDisplay 1;};
if (_mode == "refresh") then {
 private _result = ["list"] call FIELDLINK_FUNC(tablet,planFile);private _rows = [];
 if (_result select 0) then {
  { _x params ["_name","_modified"];private _r = ["read",_name] call FIELDLINK_FUNC(tablet,planFile);private _valid = false;private _terrain = "Unknown";private _title = _name;private _count = 0;
   if (_r select 0) then {private _f = _r select 1;if (_f isEqualType [] && {count _f == 4} && {(_f select 1) isEqualType ""}) then {_terrain = _f select 1;_valid = [_f,_terrain] call FIELDLINK_FUNC(tablet,plannerValidate);if (_valid) then {_title = _f select 2 select 0;_count = count (_f select 2 select 3);};};};
   _rows pushBack [_name,_title,_terrain,_count,_modified,_valid && {_terrain == worldName}];
  } forEach (_result select 1);
 } else {_d setVariable ["status",_result select 1];};
 _d setVariable ["files",_rows];if (_canPublish) then {[player,"list",[]] remoteExecCall ["fieldlink_fnc_tablet_plannerServer",2];};
};
if (_mode == "meta" && {_v isEqualType []} && {count _v == 4}) then {
 _v params ["_title","_index","_name","_description"];private _candidate = parseSimpleArray str fieldlink_tablet_opsDraft;
 _candidate set [0,[_title] call _decode];
 if (_index isEqualType 0 && {_index >= 0} && {_index < count (_candidate select 3)}) then {(_candidate select 3 select _index) set [0,[_name] call _decode];(_candidate select 3 select _index) set [1,[_description] call _decode];};
 if ([_candidate,worldSize] call FIELDLINK_FUNC(tablet,opsValidate)) then {fieldlink_tablet_opsDraft = _candidate;} else {_d setVariable ["status","Name or description exceeds the plan limits."];};
};
if (_mode == "new") then {
 if (_dirty && {_v isNotEqualTo true}) exitWith {_d setVariable ["status","Save your draft first, or choose Discard and New."];};
 fieldlink_tablet_opsDraft = ["",[],[],[]];_d setVariable ["phaseIds",[]];_d setVariable ["target",""];_d setVariable ["revision",0];_d setVariable ["filename",""];_d setVariable ["clean",str [fieldlink_tablet_opsDraft,[]]];
 ["editor"] call FIELDLINK_FUNC(tablet,opsLocal);
};
if (_mode == "save" && {_v isEqualType []} && {count _v == 2}) then {
 if ((_d getVariable ["opsPoints",[]]) isNotEqualTo []) exitWith {_d setVariable ["status","Confirm or clear the unfinished outline before saving."];};
 private _name = [_v select 0] call _decode;private _overwrite = (_v select 1) isEqualTo true;
 private _r = ["write",_name,call _file,_overwrite] call FIELDLINK_FUNC(tablet,planFile);
 if (_r select 0) then {_d setVariable ["filename",_name];_d setVariable ["clean",str [fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]]];_d setVariable ["status","Draft exported. No live operation was changed."];["refresh"] call FIELDLINK_FUNC(tablet,planner);} else {_d setVariable ["status",_r select 1];};
};
if (_mode in ["editFile","loadFile"] && {_v isEqualType []} && {count _v == 4}) then {
 _v params ["_name","_side","_target","_discard"];
 if (_dirty && {_discard isNotEqualTo true}) exitWith {_d setVariable ["status","Save your private edits before loading another file, or confirm discarding them."];};
 private _r = ["read",[_name] call _decode] call FIELDLINK_FUNC(tablet,planFile);
 if (!(_r select 0) || {!([_r select 1] call FIELDLINK_FUNC(tablet,plannerValidate))}) exitWith {_d setVariable ["status","Cannot open this plan: invalid file or different terrain."];};
 private _f = _r select 1;fieldlink_tablet_opsDraft = _f select 2;_d setVariable ["phaseIds",_f select 3];_d setVariable ["filename",[_name] call _decode];
 _d setVariable ["target",""];_d setVariable ["revision",0];_d setVariable ["replacement",-1];_d setVariable ["audience",_side];_d setVariable ["clean",str [fieldlink_tablet_opsDraft,_f select 3]];
 ["editor"] call FIELDLINK_FUNC(tablet,opsLocal);
 if (_mode == "loadFile") then {
  private _rows = _d getVariable ["operations",[]];private _i = _rows findIf {(_x select 0) == _target};
  if (_target != "" && {_i >= 0}) then {_d setVariable ["target",_target];_d setVariable ["revision",_rows select _i select 3];};
  ["publish",[_side,-1]] call FIELDLINK_FUNC(tablet,planner);
 } else {_d setVariable ["status","File opened as a private draft."];};
};
if (_mode == "editLive" && {_v isEqualType ""} && {_canPublish}) then {
 if (_dirty) then {_d setVariable ["status","Save your private edits before opening a published operation."];} else {_d setVariable ["requestedOperation",_v];[player,"get",[_v]] remoteExecCall ["fieldlink_fnc_tablet_plannerServer",2];};
};
if (_mode == "publishSeparate") then {_d setVariable ["lastPublish",[]];_d setVariable ["target",""];_d setVariable ["revision",0];_mode = "publish";};
if (_mode == "publish" && {_canPublish} && {!(_d getVariable ["publishing",false])} && {_v isEqualType []} && {count _v == 2}) then {
 _v params ["_side","_phase"];
 if ((_d getVariable ["opsPoints",[]]) isNotEqualTo []) exitWith {_d setVariable ["status","Confirm or clear the unfinished outline before publishing."];};
 if (!(_side in ["WEST","EAST","GUER","CIV"]) || {!(_phase isEqualType 0)}) exitWith {};
 private _payload = [_d getVariable ["target",""],_d getVariable ["revision",0],_side,call _file,_phase];
 ["cancel"] call FIELDLINK_FUNC(tablet,marker);(_d getVariable ["mapControl",controlNull]) ctrlEnable false;
 _d setVariable ["publishSignature",str [fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]]];
 _d setVariable ["audience",_side];_d setVariable ["replacement",_phase];_d setVariable ["publishing",true];_d setVariable ["status","Publishing. Waiting for server confirmation..."];
 [_d,str _payload,player] spawn {
  disableSerialization;params ["_d","_text","_person"];private _last = _d getVariable ["lastPublish",[]];private _token = if (count _last == 2 && {(_last select 0) == _text}) then {_last select 1} else {format ["%1:%2",diag_tickTime,random 1e6]};_d setVariable ["lastPublish",[_text,_token]];private _total = ceil (count _text/6000);_d setVariable ["publishToken",_token];
  for "_i" from 0 to (_total-1) do {if (isNull _d || {player != _person}) exitWith {};[_person,"upload",[_token,_i,_total,_text select [_i*6000,6000]]] remoteExecCall ["fieldlink_fnc_tablet_plannerServer",2];uiSleep .1;};
  uiSleep 10;if (!isNull _d && {_d getVariable ["publishing",false]}) then {_d setVariable ["publishing",false];(_d getVariable ["mapControl",controlNull]) ctrlEnable true;_d setVariable ["status","No publication confirmation. Refresh published operations before retrying."];["state"] call FIELDLINK_FUNC(tablet,planner);};
 };
};
if (_mode == "draw" && {_v isEqualType []} && {count _v == 2} && {(_v select 0) in ["tool","color"]}) then {if !(_d getVariable ["opsEdit",false]) then {["editor"] call FIELDLINK_FUNC(tablet,opsLocal);};_v call FIELDLINK_FUNC(tablet,drawingLocal);};
if (_mode == "ops" && {_v isEqualType []} && {count _v == 2} && {(_v select 0) in ["editor","select","confirmArea","completePlacement","closeArea","undoPoint","deletePoint","clearArea","undo","undoMarker","phaseUp","phaseRemove","editArea","previewDraft","markerTool","markerColor","deselectMarker"]}) then {
 _v params ["_action","_value"];private _ids = _d getVariable ["phaseIds",[]];
 if (_action in ["phaseUp","phaseRemove"] && {_value isEqualType 0} && {_value >= 0} && {_value < count _ids}) then {if (_action == "phaseRemove") then {_ids deleteAt _value;} else {if (_value > 0) then {private _id = _ids deleteAt _value;_ids insert [_value-1,[_id]];};};_d setVariable ["phaseIds",_ids];};
 _v call FIELDLINK_FUNC(tablet,opsLocal);
 while {count _ids < count (fieldlink_tablet_opsDraft select 3)} do {_ids pushBack format ["%1:%2:%3",diag_tickTime,count _ids,random 1e9];};_d setVariable ["phaseIds",_ids];
};
if (_mode in ["listMarkers","importMarkers"]) then {[_mode,_v] call FIELDLINK_FUNC(tablet,plannerImport);};
["state"] call FIELDLINK_FUNC(tablet,planner);
