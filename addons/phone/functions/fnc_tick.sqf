#include "\z\fieldlink\addons\main\script_function.hpp"
if (isNull player) exitWith {};
private _hasPhone = alive player && {([player,"Phone"] call FIELDLINK_FUNC(main,deviceItem) != "")};
private _fresh = diag_tickTime - (missionNamespace getVariable [FIELDLINK_QVAR(phone,lastServer),-100]) < 3;
private _peer = [0,missionNamespace getVariable [FIELDLINK_QVAR(phone,peer),0]] select (_hasPhone && {_fresh});
FIELDLINK_EXTENSION callExtension format ["phone %1",_peer];
private _call = FIELDLINK_VAR(phone,call);
if (_hasPhone && {diag_tickTime-(missionNamespace getVariable [FIELDLINK_QVAR(phone,prefSentAt),-10]) > 2}) then {
 ["settings",FIELDLINK_VAR(phone,prefs)] call FIELDLINK_FUNC(phone,request); FIELDLINK_VAR(phone,prefSentAt) = diag_tickTime;
};
["tick"] call FIELDLINK_FUNC(phone,audio);
if (isNull findDisplay FIELDLINK_PHONE_IDD) exitWith {};
if (!(missionNamespace getVariable ["fieldlink_uiItemPhone",""] in (items player + assignedItems player))) exitWith {(findDisplay FIELDLINK_PHONE_IDD) closeDisplay 2;};
if (!_hasPhone || {!(([player] call FIELDLINK_FUNC(voice,communication)) select 3)}) exitWith {closeDialog 0;};
if (FIELDLINK_VAR(phone,page) == "snake" && {!FIELDLINK_VAR(phone,paused)} && {!FIELDLINK_VAR(phone,over)} && {diag_tickTime >= FIELDLINK_VAR(phone,nextStep)}) then {
    FIELDLINK_VAR(phone,nextStep) = diag_tickTime + ((0.18 - FIELDLINK_VAR(phone,score)*0.0002) max 0.07);
    call FIELDLINK_FUNC(phone,step);
    [] call FIELDLINK_FUNC(phone,render);
};
