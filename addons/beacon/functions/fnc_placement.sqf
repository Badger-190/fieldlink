#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_action","cancel"],["_data",[]]];
if (!hasInterface) exitWith {false};
private _state = missionNamespace getVariable ["fieldlink_beacon_placement",[]];
if (_action == "begin") exitWith {
 _data params ["_source","_token","_mode"];
 if (_state isNotEqualTo [] || {(missionNamespace getVariable ["fieldlink_radios_placement",[]]) isNotEqualTo []} || {(missionNamespace getVariable ["fieldlink_jamming_moveLocal",[]]) isNotEqualTo []} || {!([player] call fieldlink_fnc_beacon_available)}) exitWith {["cancel",_source,[],0,_token] call fieldlink_fnc_beacon_request;false};
 private _class = typeOf _source;
 if (_mode == "grab") then {_class = [configOf _source,"fieldlink_beacon_class","fieldlink_rescue_beacon",_source getVariable ["fieldlink_beacon_storedClass",""]] call FIELDLINK_FUNC(main,equipmentClass);};
 private _preview = createSimpleObject [getText (configFile >> "CfgVehicles" >> _class >> "model"),[0,0,0],true];
 if (isNull _preview) exitWith {["cancel",_source,[],0,_token] call fieldlink_fnc_beacon_request;false};
 _preview enableSimulation false; if (_source isKindOf "fieldlink_personal_beacon") then {_preview setObjectTexture [0,(getObjectTextures _source) param [0,""]];};_preview disableCollisionWith player;_preview hideObject true;
 if (_mode == "move") then {_source hideObject true;};
 fieldlink_beacon_placement = [_preview,player,0,[],getDir player,_source,_token,_mode,0];
 fieldlink_beacon_placementEH = addMissionEventHandler ["Draw3D",{call fieldlink_fnc_beacon_placementTick;}];
 hint "Move rescue beacon: aim at a surface. Ctrl+Enter confirms, Ctrl+Backspace cancels, Ctrl+Left/Right rotates. Rebind under Fieldlink / Rescue Beacons.";
 true
};
if (_state isEqualTo []) exitWith {false};
if (_action in ["left","right"]) exitWith {_state set [2,((_state select 2)+([-5,5] select (_action == "right"))) mod 360];true};
if (_action == "confirm" && {(_state select 3) isEqualTo []}) exitWith {hint "No supporting surface. Aim at a floor, deck or ground.";true};
_state params ["_preview","_unit","_rotation","_surface","_heading","_source","_token","_mode"];
deleteVehicle _preview;
removeMissionEventHandler ["Draw3D",missionNamespace getVariable ["fieldlink_beacon_placementEH",-1]];
fieldlink_beacon_placement = [];hintSilent "";
if (_mode == "move" && {!isNull _source}) then {_source hideObject false;};
if (_action == "confirm" && {_unit isEqualTo player}) then {
 [{params ["_source","_position","_heading","_token"];["place",_source,_position,_heading,_token] call fieldlink_fnc_beacon_request;},[_source,_surface select 0,_heading,_token],0.1] call CBA_fnc_waitAndExecute;
} else {["cancel",_source,[],0,_token] call fieldlink_fnc_beacon_request;};
true
