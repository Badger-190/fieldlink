#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only completion/rollback. The original object and its mission links survive.
params ["_obj",["_surface",[]],["_heading",0],["_message","Movement cancelled. Jammer returned, switched off."]];
if (!isServer || {isNull _obj}) exitWith {};
private _m = _obj getVariable ["fieldlink_jamming_move",[]];
if (_m isEqualTo []) exitWith {};
_m params ["_unit","_token","_position","_dir","_up","_simulation","_deadline","_grant","_side"];
_obj setVariable ["fieldlink_jamming_move",[]];
_obj setVariable ["fieldlink_jamming_mover",objNull,true];
_unit setVariable ["fieldlink_jamming_moveTarget",objNull];
if (_surface isNotEqualTo [] && {alive _obj}) then {
    [_obj,_surface select 0,_surface select 1,_heading] call fieldlink_fnc_jamming_moveSnap;
    [{format ["Fieldlink jammer placement: id=%1 supportASL=%2 finalASL=%3",_obj getVariable ["fieldlink_jamming_id",-1],_surface select 0,getPosASL _obj]}] call FIELDLINK_FUNC(main,rptLog);
} else {_obj setVectorDirAndUp [_dir,_up];_obj setPosWorld _position;};
_obj hideObjectGlobal false;
_obj enableSimulationGlobal _simulation;
if (_grant && {alive _unit} && {alive _obj} && {side group _unit == _side} && {[_unit,_obj] call fieldlink_fnc_jamming_near}) then {
    _unit setVariable ["fieldlink_jamming_unlock",_obj,true];
};
if (!isNull _unit && {isPlayer _unit}) then {
    ["moveEnd",[_obj,_token,_message]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
};
