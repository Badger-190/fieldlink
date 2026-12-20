#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_target","_title","_body",["_reward",false],["_audio",[]]];
if (!isServer || {isNull _target} || {_target isKindOf "Man"} || {_target isKindOf "Logic" && {!(_reward && {typeOf _target == "fieldlink_communicationIntelModule"})}} || {_target isKindOf "EmptyDetector"}) exitWith {false};
if (_target isKindOf "fieldlink_jammer" || {!isNil {_target getVariable "fieldlink_jamming_id"}} || {(_target getVariable ["fieldlink_hacking_kind",""]) == "tower"}) exitWith {false};
if (isNil {_target getVariable "fieldlink_hacking_intelId"}) then {
 fieldlink_hacking_nextIntel = (missionNamespace getVariable ["fieldlink_hacking_nextIntel",0])+1;
 _target setVariable ["fieldlink_hacking_intelId",str fieldlink_hacking_nextIntel];
 _target setVariable ["fieldlink_hacking_unlocked",[],true];
};
private _id = _target getVariable "fieldlink_hacking_intelId";
if (isNil "fieldlink_hacking_intel") then {fieldlink_hacking_intel = createHashMap;};
fieldlink_hacking_intel set [_id,[_title select [0,120],_body select [0,12000],_target getVariable ["fieldlink_hacking_unlocked",[]],_audio]];
if (_reward) exitWith {true};
// Physical intel remains in the world; reward-only module logic is unaffected.
_target enableSimulationGlobal false;
_target setVariable ["fieldlink_hacking_kind","intel",true];
[_target] call fieldlink_fnc_jamming_intelProtect;
if (isNil "fieldlink_hacking_targets") then {fieldlink_hacking_targets = [];};
fieldlink_hacking_targets pushBackUnique _target;publicVariable "fieldlink_hacking_targets";
true
