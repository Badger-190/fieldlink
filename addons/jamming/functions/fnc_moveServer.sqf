#include "\z\fieldlink\addons\main\script_function.hpp"
// Invoked only by the authenticated server request dispatcher, or its server tick.
params ["_unit","_action","_obj",["_data",[]]];
if (!isServer || {isNull _obj}) exitWith {};
private _m = _obj getVariable ["fieldlink_jamming_move",[]];
if (_action == "moveBegin") exitWith {
    if (_m isNotEqualTo [] || {!(_obj isKindOf "fieldlink_jammer")} || {!isNull objectParent _unit} || {!isNull (_unit getVariable ["fieldlink_jamming_moveTarget",objNull])}) exitWith {};
    if ((_obj getVariable ["fieldlink_jamming_side",-1]) == -2) then {
        _obj setVariable ["fieldlink_jamming_side",[west,east,independent,civilian] find (side group _unit),true];
    };
    fieldlink_jamming_moveSerial = (missionNamespace getVariable ["fieldlink_jamming_moveSerial",0])+1;
    private _token = fieldlink_jamming_moveSerial;
    _m = [_unit,_token,getPosWorld _obj,vectorDir _obj,vectorUp _obj,simulationEnabled _obj,serverTime+15,(_unit getVariable ["fieldlink_jamming_unlock",objNull]) isEqualTo _obj,side group _unit];
    _obj setVariable ["fieldlink_jamming_move",_m];
    _obj setVariable ["fieldlink_jamming_mover",_unit,true];
    _unit setVariable ["fieldlink_jamming_moveTarget",_obj];
    private _s = +(_obj getVariable "fieldlink_jamming_state");
    _s set [0,false];_s set [1,false];_s set [6,-1];
    _obj setVariable ["fieldlink_jamming_state",_s,true];
    // Snap the hidden terminal shut before measuring its placement bounds.
    {_obj animateSource [_x,0,true];} forEach ["Lock_source","Sesame_source","Antenna_source"];
    FIELDLINK_EXTENSION callExtension format ["jammer %1 0 0 0 %2 %3 %4 %5 %6 0",_obj getVariable "fieldlink_jamming_id",_s select 2,_s select 3,_s select 4,_s select 5,parseNumber (_s select 7)];
    _obj enableSimulationGlobal false;_obj hideObjectGlobal true;
    ["moveBegin",[_obj,_token,_unit]] remoteExecCall ["fieldlink_fnc_jamming_response",owner _unit];
};
if (count _m != 9 || {(_m select 0) isNotEqualTo _unit} || {(_data param [0,-1]) isNotEqualTo (_m select 1)}) exitWith {};
if (_action == "moveCancel") exitWith {[_obj] call fieldlink_fnc_jamming_moveFinish;};
if (!alive _unit || {!isNull objectParent _unit} || {!alive _obj} || {side group _unit != (_m select 8)} || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)} || {serverTime > (_m select 6)}) exitWith {[_obj] call fieldlink_fnc_jamming_moveFinish;};
if (_action == "moveHeartbeat") exitWith {_m set [6,serverTime+5];};
if (_action == "movePlace") then {
    if (count _data != 3 || {!((_data select 1) isEqualType [])} || {!((_data select 2) isEqualType 0)} || {!finite (_data select 2)}) exitWith {[_obj] call fieldlink_fnc_jamming_moveFinish;};
    private _surface = [_unit,_data select 1,_obj] call FIELDLINK_FUNC(radios,boosterSurface);
    if (_surface isEqualTo []) exitWith {[_obj,[],0,format ["Placement rejected: %1. Jammer returned to its starting position.",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementReason),"No supporting surface"]]] call fieldlink_fnc_jamming_moveFinish;};
    [_obj,_surface,_data select 2,"Jammer placed, switched off. Open it and initiate jamming for a fresh warm-up."] call fieldlink_fnc_jamming_moveFinish;
};
