#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_action","start"]];
if (!hasInterface) exitWith {false};
private _state = missionNamespace getVariable [FIELDLINK_QVAR(radios,placement),[]];
if (_action == "start") exitWith {
    if (_state isNotEqualTo [] || {(missionNamespace getVariable ["fieldlink_beacon_placement",[]]) isNotEqualTo []} || {(missionNamespace getVariable ["fieldlink_jamming_moveLocal",[]]) isNotEqualTo []} || {!([player] call FIELDLINK_FUNC(radios,boosterAvailable))}) exitWith {false};
    private _item = [player,"Booster"] call FIELDLINK_FUNC(main,deviceItem);
    private _objectClass = [configFile >> "CfgWeapons" >> _item,"fieldlink_booster_object",FIELDLINK_BOOSTER_OBJECT] call FIELDLINK_FUNC(main,equipmentClass);
    private _preview = createVehicleLocal [_objectClass,[0,0,0],[],0,"CAN_COLLIDE"];
    if (isNull _preview) exitWith {false};
    _preview enableSimulation false;
    _preview disableCollisionWith player;
    _preview hideObject true;
    FIELDLINK_VAR(radios,placement) = [_preview,player,0,[],0,_item];
    FIELDLINK_VAR(radios,placementEH) = addMissionEventHandler ["Draw3D",{call FIELDLINK_FUNC(radios,boosterPlacementTick);}];
    hint "Booster placement: walk and turn to position. Default controls: Ctrl+Left/Right rotates; Ctrl+Enter confirms; Ctrl+Backspace cancels. Rebind under Fieldlink addon controls.";
    true
};
if (_state isEqualTo []) exitWith {false};
if (_action in ["left","right"]) exitWith {
    _state set [2,((_state select 2)+([-5,5] select (_action == "right"))) mod 360];
    true
};
if (_action == "confirm" && {(_state select 3) isEqualTo []}) exitWith {hint format ["Booster: %1",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementReason),"Move to clear ground"]];true};
// Delete the non-networked preview before the server checks collision at this location.
private _contact = +(_state select 3);
private _heading = _state select 4;
private _unit = _state select 1;
private _item = _state select 5;
deleteVehicle (_state select 0);
removeMissionEventHandler ["Draw3D",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementEH),-1]];
FIELDLINK_VAR(radios,placement) = [];
hintSilent "";
if (_action == "confirm" && {_unit isEqualTo player}) then {
    // Deletion may leave local geometry until the frame ends (especially on a hosted server).
    [{
        params ["_unit","_position","_heading","_request","_item"];
        if (_unit isEqualTo player && {[_unit] call FIELDLINK_FUNC(radios,boosterAvailable)}) then {
            ["deploy",objNull,_position,_heading,_request,_item] call FIELDLINK_FUNC(radios,boosterRequest);
        };
    },[_unit,_contact select 0,_heading,diag_tickTime,_item],0.1] call CBA_fnc_waitAndExecute;
};
true
