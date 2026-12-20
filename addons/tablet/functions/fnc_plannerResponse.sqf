#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
disableSerialization;
params ["_kind","_data"];
private _d = uiNamespace getVariable ["fieldlink_tablet_display",displayNull];
if (isNull _d || {!(_d getVariable ["planner",false])}) exitWith {};
if (_kind == "list") then {_d setVariable ["operations",_data];};
if (_kind == "error") then {_d setVariable ["status",_data];_d setVariable ["publishing",false];(_d getVariable ["mapControl",controlNull]) ctrlEnable true;};
if (_kind == "published" && {(_data param [3,""]) == (_d getVariable ["publishToken","none"])}) then {_d setVariable ["lastPublish",[]];_d setVariable ["target",_data select 0];_d setVariable ["revision",_data select 1];_d setVariable ["status",_data select 2];_d setVariable ["publishing",false];(_d getVariable ["mapControl",controlNull]) ctrlEnable true;_d setVariable ["clean",_d getVariable ["publishSignature",""]];[player,"list",[]] remoteExecCall ["fieldlink_fnc_tablet_plannerServer",2];};
if (_kind == "chunk") then {
 _data params ["_token","_i","_total","_text"];
 private _chunks = _d getVariable ["download",[]];
 if (_i == 0) then {_chunks = [_token,_total,[]];};
 if (count _chunks == 3 && {_token == (_chunks select 0)} && {_total == (_chunks select 1)} && {_total <= 50} && {_i == count (_chunks select 2)}) then {
  (_chunks select 2) pushBack _text;_d setVariable ["download",_chunks];
  if (_i+1 == _total) then {
   private _value = parseSimpleArray ((_chunks select 2) joinString "");
   if (count _value == 5 && {(_value select 0) == (_d getVariable ["requestedOperation",""])} && {str [fieldlink_tablet_opsDraft,_d getVariable ["phaseIds",[]]] == (_d getVariable ["clean",""])} && {[_value select 4] call FIELDLINK_FUNC(tablet,plannerValidate)}) then {
    _value params ["_target","_revision","_side","_phase","_file"];
    fieldlink_tablet_opsDraft = _file select 2;_d setVariable ["phaseIds",_file select 3];
    _d setVariable ["target",_target];_d setVariable ["revision",_revision];_d setVariable ["audience",_side];_d setVariable ["replacement",-1];
    _d setVariable ["filename",""];_d setVariable ["clean",str [fieldlink_tablet_opsDraft,_file select 3]];_d setVariable ["status","Editing a private copy. Publish Changes updates the live operation."];
   };
  };
 };
};
["state"] call FIELDLINK_FUNC(tablet,planner);
