#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_logic",objNull]];
if (!isServer || {is3DEN} || {isNull _logic}) exitWith {};
if (_logic getVariable ["fieldlink_jamming_initialized",false]) exitWith {};
_logic setVariable ["fieldlink_jamming_initialized",true];
private _directional = _logic getVariable ["Directional",false];
private _range = _logic getVariable ["Range",5];
private _bearing = _logic getVariable ["Bearing",0];
private _low = _logic getVariable ["Low",30];
private _high = _logic getVariable ["High",512];
if ([_range,_bearing,_low,_high] findIf {!(_x isEqualType 0) || {!finite _x}} >= 0) exitWith {[{"Fieldlink: invalid jammer module numeric settings."}] call FIELDLINK_FUNC(main,rptLog);};
if (!(_directional isEqualType true)) exitWith {};
private _max = [10,20] select _directional;
if (_range < 0.5 || {_range > _max} || {_bearing < 0} || {_bearing >= 360} || {_low < 30} || {_high > 512} || {_low > _high}) exitWith {[{"Fieldlink: jammer module settings out of range; module ignored."}] call FIELDLINK_FUNC(main,rptLog);};
if (abs (_low*10-round (_low*10)) > 0.001 || {abs (_high*10-round (_high*10)) > 0.001}) exitWith {[{"Fieldlink: jammer module channel precision must be 0.1."}] call FIELDLINK_FUNC(main,rptLog);};
private _objects = synchronizedObjects _logic;
private _jammers = [];
{
 if ((_x isKindOf "fieldlink_jammer" || {_x isKindOf "LandVehicle"} || {_x isKindOf "Air"} || {_x isKindOf "Ship"}) && {alive _x}) then {
  if (isNull (_x getVariable ["fieldlink_jamming_module",objNull])) then {
   _x setVariable ["fieldlink_jamming_module",_logic];
   _x setVariable ["fieldlink_jamming_vehicle",!(_x isKindOf "fieldlink_jammer"),true];
   _x setVariable ["fieldlink_jamming_side",_logic getVariable ["OwnerSide",-1],true];
   [_x] call fieldlink_fnc_jamming_register;
   _x setVariable ["fieldlink_jamming_state",[false,false,_range*1000,_bearing,round (_low*10),round (_high*10),-1,_directional],true];
   _jammers pushBack _x;
  } else {[{"Fieldlink: multiple jammer modules synchronized to one crate; first configuration retained."}] call FIELDLINK_FUNC(main,rptLog);};
 };
} forEach _objects;
_logic setVariable ["fieldlink_hacking_targets",_jammers,true];
if (_jammers isEqualTo [] || {!(_logic getVariable ["AutoStart",true])}) exitWith {};
private _triggers = _objects select {_x isKindOf "EmptyDetector"};
// Poll only trigger state, on the server. Edge changes never repeatedly restart warm-up.
[{
 params ["_args","_handle"];
 _args params ["_logic","_jammers","_triggers"];
 if (isNull _logic || {_jammers findIf {alive _x} < 0}) exitWith {[_handle] call CBA_fnc_removePerFrameHandler;};
 private _active = _triggers isEqualTo [] || {_triggers findIf {!isNull _x && {triggerActivated _x}} >= 0};
 if (_active isNotEqualTo (_logic getVariable ["fieldlink_jamming_triggerActive",false])) then {
  _logic setVariable ["fieldlink_jamming_triggerActive",_active];
  {
   if (alive _x) then {
    private _s = +(_x getVariable "fieldlink_jamming_state");
    private _start = _active && {!isObjectHidden _x} && {isNull attachedTo _x} && {isNull isVehicleCargo _x};
    _s set [0,_start];_s set [1,_start];_s set [6,[-1,serverTime] select _start];
    _x setVariable ["fieldlink_jamming_state",_s,true];
    [_x,[0,3] select _start] call fieldlink_fnc_jamming_animate;
   };
  } forEach _jammers;
 };
 if (_triggers isEqualTo []) then {[_handle] call CBA_fnc_removePerFrameHandler;};
},0.25,[_logic,_jammers,_triggers]] call CBA_fnc_addPerFrameHandler;
