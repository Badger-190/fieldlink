#include "\z\fieldlink\addons\main\script_function.hpp"
// Called only after radios/server authenticates the request sender.
params ["_unit","_action","_id","_data"];
private _curator = getAssignedCuratorLogic _unit;
private _object = objectFromNetId _id;
if (isNull _curator || {isNull _object} || {!(_object isKindOf "fieldlink_radio_station")} || {!(_object in curatorEditableObjects _curator)} || {damage _object >= 1}) exitWith {
 [{"[Fieldlink] Placed radio configuration rejected: invalid target or curator access."}] call FIELDLINK_FUNC(main,rptLog);
};
private _band = parseNumber (([getText (configOf _object >> "fieldlink_radioClass")] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE);
private _revision = _object getVariable ["fieldlink_worldRevision",0];
private _message = "";
private _saved = false;
if (_action == "worldEdit") then {
 private _logic = _data param [0,objNull,[objNull]];
 if (isNull _logic || {typeOf _logic != "fieldlink_worldRadioZeus"} || {!(_logic in curatorEditableObjects _curator)}) exitWith {};
 deleteVehicle _logic;
 _unit setVariable ["fieldlink_worldEditor",[_object,serverTime+1800]];
};
private _session = _unit getVariable ["fieldlink_worldEditor",[objNull,-1]];
if ((_session select 0) != _object || {serverTime > (_session select 1)}) exitWith {};
if (_action == "worldSave") then {
 private _plan = _data param [0,[],[[]]];
 private _expected = _data param [1,-1,[0]];
 if (_expected != _revision) then {_message = "This radio was changed by another curator. Close and reopen its configuration.";} else {
  private _profile = [];
  if (count _plan == 5) then {_profile = ([_band]+_plan) call FIELDLINK_FUNC(radios,worldProfile);};
  if (_profile isEqualTo []) then {_message = "Invalid radio plan. Check frequencies, channels and monitors.";} else {
   _object setVariable ["fieldlink_worldPlan",str _plan];
   _object setVariable ["fieldlink_worldProfile",_profile];
   _revision = _revision+1;_object setVariable ["fieldlink_worldRevision",_revision];
   [_object] call FIELDLINK_FUNC(radios,worldRegister);
   _saved = true;_message = "Placed radio configured.";
   [{format ["[Fieldlink] Zeus configured placed radio %1 revision %2",_id,_revision]}] call FIELDLINK_FUNC(main,rptLog);
  };
 };
};
private _plan = parseSimpleArray (_object getVariable ["fieldlink_worldPlan","[]"]);
if (count _plan != 5) then {_plan = [[111,30] select _band,[111.1,30.1] select _band,[],0,[]];};
private _rows = [];
{
 private _r = _y;
 if ((_r select 2) == (["SR","LR"] select _band)) then {
  _rows pushBack [_r select 0,(_r select 1)/10,(_r param [6,_r select 1])/10,["",_r select 4] select (_r select 5),if (count _r == 9) then {["",_r select 7] select (_r select 8)} else {["",_r select 4] select (_r select 5)}];
 };
} forEach (missionNamespace getVariable ["fieldlink_radios_presets",createHashMap]);
["worldEditor",[_object,_band,_plan,_rows,_revision,_message,_saved,_action]] remoteExecCall [FIELDLINK_QFUNC(radios,presetResponse),owner _unit];
