#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
if (!isServer || {isNull _object} || {!(_object isKindOf "RuggedTerminal_01_communications_hub_F")} || {_object in fieldlink_broadcast_stations}) exitWith {};
private _started=diag_tickTime;
private _used = fieldlink_broadcast_stations apply {_x getVariable ["fieldlink_broadcast_id",0]};
private _id = 0;for "_i" from 1 to 8 do {if !(_i in _used) exitWith {_id=_i;};};
if (_id == 0) exitWith { [{"Fieldlink broadcast registration failed: eight-station limit."}] call FIELDLINK_FUNC(main,rptLog);};
_object setVariable ["fieldlink_broadcast_id",_id,true];
private _profile = [_object getVariable ["fieldlink_broadcast_name",""],_object getVariable ["fieldlink_broadcast_frequency",100],_object getVariable ["fieldlink_broadcast_range",5000],_object getVariable ["fieldlink_broadcast_realism",false],_object getVariable ["fieldlink_broadcast_microphone",true]];
if (([_profile] call FIELDLINK_FUNC(broadcast,profile)) isEqualTo []) then {_profile=["",100,5000,false,true];};
_object setVariable ["fieldlink_broadcast_profile",_profile,true];
_object setVariable ["fieldlink_broadcast_queue",[],true];_object setVariable ["fieldlink_broadcast_track",0,true];
_object setVariable ["fieldlink_broadcast_epoch",1];
fieldlink_broadcast_stations pushBack _object;publicVariable "fieldlink_broadcast_stations";
[{format ["Fieldlink broadcast registered: %1 id=%2",netId _object,_id]}] call FIELDLINK_FUNC(main,rptLog);

["registration",_started] call FIELDLINK_FUNC(main,timing);
