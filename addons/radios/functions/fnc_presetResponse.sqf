#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {!isRemoteExecuted} || {remoteExecutedOwner != 2}) exitWith {};
params ["_kind","_data"];
if (_kind == "worldEditor") exitWith {["zeusResponse",_data] call FIELDLINK_FUNC(radios,worldEden);};
if (_kind == "editor") then {
 [_data] spawn {
  disableSerialization;params ["_data"];
  if (isNull getAssignedCuratorLogic player) exitWith {};
  uiNamespace setVariable ["fieldlink_presetEditorData",_data];
  private _d = findDisplay 17700;
  if (isNull _d) then {
   sleep 0.2;
   if (!isNull findDisplay 312) then {(findDisplay 312) createDisplay "fieldlink_presetDialog";};
  } else {["refresh",_d] call FIELDLINK_FUNC(radios,presetEditor);};
 };
};
