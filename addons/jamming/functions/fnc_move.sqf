#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_action","cancel"],["_data",[]]];
if (!hasInterface) exitWith {false};
private _m = missionNamespace getVariable ["fieldlink_jamming_moveLocal",[]];
if (_action == "begin") exitWith {
    _data params ["_obj","_token","_unit"];
    if (_m isNotEqualTo [] || {(missionNamespace getVariable ["fieldlink_beacon_placement",[]]) isNotEqualTo []} || {(missionNamespace getVariable [FIELDLINK_QVAR(radios,placement),[]]) isNotEqualTo []} || {_unit isNotEqualTo player} || {!alive _unit} || {!alive _obj} || {!isNull objectParent _unit}) exitWith {["moveCancel",_obj,[_token]] call fieldlink_fnc_jamming_request;false};
    // A model-only preview cannot register as a second live jammer.
    private _preview = createSimpleObject [getText (configOf _obj >> "model"),[0,0,0],true];
    if (isNull _preview) exitWith {["moveCancel",_obj,[_token]] call fieldlink_fnc_jamming_request;false};
    {_preview setObjectTexture [_forEachIndex,_x];} forEach getObjectTextures _obj;
    _preview enableSimulation false;_preview disableCollisionWith _unit;_preview hideObject true;
    fieldlink_jamming_moveLocal = [_preview,_obj,_token,_unit,0,[],getDir _unit,0];
    fieldlink_jamming_moveEH = addMissionEventHandler ["Draw3D",{["tick"] call fieldlink_fnc_jamming_move;}];
    hint "Move jammer: walk and aim to position. Default controls: Ctrl+Left/Right rotate, Ctrl+Enter confirms, Ctrl+Backspace cancels. Rebind under Fieldlink Jamming addon controls.";
    true
};
if (_m isEqualTo []) exitWith {false};
_m params ["_preview","_obj","_token","_unit","_rotation","_surface","_heading","_nextHeartbeat"];
if (_action == "tick") exitWith {
    if (isNull _preview || {_unit isNotEqualTo player} || {!alive _unit} || {!alive _obj} || {!isNull objectParent _unit} || {!(([_unit,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {["cancel"] call fieldlink_fnc_jamming_move;};
    if (diag_tickTime >= _nextHeartbeat) then { _m set [7,diag_tickTime+1];["moveHeartbeat",_obj,[_token]] call fieldlink_fnc_jamming_request;};
    private _position = (eyePos _unit) vectorAdd ((getCameraViewDirection _unit) vectorMultiply 2.5);
    _surface = [_unit,_position,_preview] call FIELDLINK_FUNC(radios,boosterSurface);
    _m set [5,_surface];_heading = getDir _unit+_rotation;_m set [6,_heading];
    private _ground = if (_surface isEqualTo []) then {_position} else {_surface select 0};
    [_preview,_ground,if (_surface isEqualTo []) then {[0,0,1]} else {_surface select 1},_heading] call fieldlink_fnc_jamming_moveSnap;
    _preview hideObject false;
    drawIcon3D ["",[[1,0.25,0.15,1],[0.3,1,0.3,1]] select (_surface isNotEqualTo []),ASLToAGL (_ground vectorAdd [0,0,1]),0,0,0,if (_surface isEqualTo []) then {format ["BLOCKED: %1",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementReason),"No surface"]]} else {"READY: confirm jammer placement"},2,0.035,"RobotoCondensedBold"];
    true
};
if (_action in ["left","right"]) exitWith {_m set [4,_rotation+([-5,5] select (_action == "right"))];true};
if (_action == "confirm" && {_surface isEqualTo []}) exitWith {hint "Aim at a nearby supporting surface.";true};
if (_action == "end" && {(_data param [0,-1]) isNotEqualTo _token}) exitWith {false};
deleteVehicle _preview;
removeMissionEventHandler ["Draw3D",missionNamespace getVariable ["fieldlink_jamming_moveEH",-1]];
fieldlink_jamming_moveLocal = [];hintSilent "";
if (_action == "confirm") then {
    [{params ["_obj","_token","_surface","_heading"];["movePlace",_obj,[_token,_surface select 0,_heading]] call fieldlink_fnc_jamming_request;},[_obj,_token,+_surface,_heading],0.1] call CBA_fnc_waitAndExecute;
} else {if (_action != "end") then {["moveCancel",_obj,[_token]] call fieldlink_fnc_jamming_request;};};
true
