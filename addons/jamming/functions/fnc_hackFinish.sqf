#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_outcome",["_reason",""]];
if (!isServer) exitWith {};
private _state = _unit getVariable ["fieldlink_jamming_hack",[]];
if (count _state < 9) exitWith {};
_state params ["_obj","_token","_end","_p","_type","_goal","_side","_revision","_duration"];
_unit setVariable ["fieldlink_jamming_hack",[]];
if (_outcome == "success") then {
 if (!([_unit,_obj] call fieldlink_fnc_jamming_hackEligible) || {([_unit,_obj] call fieldlink_fnc_jamming_hackGoal) != _goal} || {(_obj getVariable ["fieldlink_hacking_revision",0]) != _revision} || {side group _unit != _side}) then {_outcome = "cancel";_reason = "targetChanged";};
};
if (_outcome == "success") then {
 switch (_goal) do {
  case "jammer": {_unit setVariable ["fieldlink_jamming_unlock",_obj,true];};
  case "disable": {[_obj,true,_obj getVariable ["fieldlink_hacking_missionLong",false],_obj getVariable ["fieldlink_hacking_duration",600],_unit,"hack"] call fieldlink_fnc_jamming_towerSet;};
  case "restore": {[_obj,false,false,0,_unit,"hack"] call fieldlink_fnc_jamming_towerSet;};
  case "intel": {
   [_obj,_side,_unit] call fieldlink_fnc_jamming_intelAward;
  };
 };
};
[_obj,_outcome,_unit,_reason] call fieldlink_fnc_jamming_hackEvent;
private _retry = if (_outcome == "success") then {0} else {serverTime+(missionNamespace getVariable ["fieldlink_jamming_retryDelay",5])};
_unit setVariable ["fieldlink_jamming_retryAt",_retry];
["hackEnd",[_outcome == "success",_retry,_obj,_goal,_outcome,_token]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
