#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
{
 private _unit = _x;
 private _unlock = _unit getVariable ["fieldlink_jamming_unlock",objNull];
 if (!isNull _unlock && {!alive _unlock || {!alive _unit} || {!([_unit,_unlock,5] call fieldlink_fnc_jamming_near)} || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)}}) then {_unit setVariable ["fieldlink_jamming_unlock",objNull,true];};
 private _h = _unit getVariable ["fieldlink_jamming_hack",[]];
 if (count _h >= 9) then {
  private _obj = _h select 0;
  if (!alive _unit || {!alive _obj && {(_obj getVariable ["fieldlink_hacking_kind",""]) != "tower"}} || {!([_unit,_obj,5] call fieldlink_fnc_jamming_near)} || {!isNull objectParent _unit} || {([_unit,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) == "")} || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)} || {side group _unit != (_h select 6)} || {!([_unit,_obj] call fieldlink_fnc_jamming_hackEligible) || {([_unit,_obj] call fieldlink_fnc_jamming_hackGoal) != (_h select 5)}} || {(_obj getVariable ["fieldlink_hacking_revision",0]) != (_h select 7)}) then {
   [_unit,"cancel","interrupted"] call fieldlink_fnc_jamming_hackFinish;
  } else {
   if (serverTime >= (_h select 2)) then {[_unit,"failure","timeout"] call fieldlink_fnc_jamming_hackFinish;} else {
    if (serverTime >= (_h select 9) && {(_h select 4) in ["tune","packet"]}) then {
     private _step = [_h select 4,_h select 3,[-1],serverTime] call fieldlink_fnc_jamming_gameStep;
     _h set [3,_step select 1];
     switch (_step select 0) do {
      case 1: {[_unit,"success"] call fieldlink_fnc_jamming_hackFinish;};
      case -1: {[_unit,"failure","mistake"] call fieldlink_fnc_jamming_hackFinish;};
      default {["hackBoard",_h] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];};
     };
    };
   };
  };
 };
} forEach allPlayers;
