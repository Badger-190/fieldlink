#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_obj"];
if (!isServer || {isNull _obj} || {!(_obj isKindOf "fieldlink_jammer") && {!(_obj getVariable ["fieldlink_jamming_vehicle",false])}}) exitWith {};
if (isNil "fieldlink_jamming_registry") then {fieldlink_jamming_registry = createHashMap;fieldlink_jamming_nextId = 1;};
if (!isNil {_obj getVariable "fieldlink_jamming_id"}) exitWith {};
// -2 means an unclaimed plain object; -1 remains module-locked for everyone.
if (isNil {_obj getVariable "fieldlink_jamming_side"}) then {_obj setVariable ["fieldlink_jamming_side",-2,true];};
private _id = fieldlink_jamming_nextId;fieldlink_jamming_nextId = _id+1;
_obj setVariable ["fieldlink_jamming_id",_id,true];fieldlink_jamming_registry set [_id,_obj];
[{format ["Fieldlink jammer registered: %1 id=%2",typeOf _obj,_id]}] call FIELDLINK_FUNC(main,rptLog);
if (isNil {_obj getVariable "fieldlink_jamming_state"}) then {
 _obj setVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false],true];
 [_obj,0] call fieldlink_fnc_jamming_animate;
};
_obj addEventHandler ["Killed",{
 params ["_obj"];
 private _s = +(_obj getVariable ["fieldlink_jamming_state",[false,false,5000,0,300,5120,-1,false]]);
 _s set [0,false];_s set [1,false];_s set [6,-1];
 _obj setVariable ["fieldlink_jamming_state",_s,true];
 FIELDLINK_EXTENSION callExtension format ["jammer %1 0 0 0 %2 %3 %4 %5 %6 0",_obj getVariable "fieldlink_jamming_id",_s select 2,_s select 3,_s select 4,_s select 5,parseNumber (_s select 7)];
}];
