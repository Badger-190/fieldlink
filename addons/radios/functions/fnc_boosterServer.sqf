#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_target",objNull,[objNull]],["_requested",[],[[]]],["_heading",0,[0]],["_request",-1,[0]],["_item","",[""]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _host = !isRemoteExecuted && {hasInterface} && {local _unit} && {_unit isEqualTo player};
if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (!(_action in ["deploy","collapse"])) exitWith {};
if (serverTime - (_unit getVariable [FIELDLINK_QVAR(radios,lastBoosterAction),-10]) < 1) exitWith {};
_unit setVariable [FIELDLINK_QVAR(radios,lastBoosterAction),serverTime];
private _notice = {
    params ["_message"];
    if (_host) then {[_message] call FIELDLINK_FUNC(radios,boosterNotice);} else {[_message] remoteExecCall [FIELDLINK_QFUNC(radios,boosterNotice),owner _unit];};
};
if (_action == "deploy") exitWith {
    if (!([_unit] call FIELDLINK_FUNC(radios,boosterAvailable))) exitWith {};
    if (!finite _heading || {!finite _request} || {_request < 0} || {_request <= (_unit getVariable [FIELDLINK_QVAR(radios,lastPlacement),-1])}) exitWith {};
    _unit setVariable [FIELDLINK_QVAR(radios,lastPlacement),_request];
    private _held = [_unit,"Booster",_item] call FIELDLINK_FUNC(main,deviceItem);
    if (_held == "" || {_item != "" && {_held != _item}} || {!(_held in items _unit)}) exitWith {};
    _item = _held;
    private _objectClass = [configFile >> "CfgWeapons" >> _item,"fieldlink_booster_object",FIELDLINK_BOOSTER_OBJECT] call FIELDLINK_FUNC(main,equipmentClass);
    private _surface = [_unit,_requested] call FIELDLINK_FUNC(radios,boosterSurface);
    if (_surface isEqualTo []) exitWith {[format ["Fieldlink: %1. Booster stays in inventory.",missionNamespace getVariable [FIELDLINK_QVAR(radios,placementReason),"Placement blocked"]]] call _notice;};
    private _antenna = createVehicle [_objectClass,ASLToATL (_surface select 0),[],0,"CAN_COLLIDE"];
    if (isNull _antenna) exitWith {["Fieldlink: antenna could not be deployed."] call _notice;};
    _antenna enableSimulationGlobal false;
    [_antenna,_surface select 0,_surface select 1,_heading] call FIELDLINK_FUNC(radios,boosterSnap);
    private _count = { _x == _item } count items _unit;
    _unit removeItem _item;
    if (({_x == _item} count items _unit) >= _count) exitWith {deleteVehicle _antenna;["Fieldlink: booster item could not be removed. Try again."] call _notice;};
    if (!isNil "fieldlink_fnc_emp_convert") then {[_unit,_item,_antenna,"*"] call fieldlink_fnc_emp_convert;};
    _antenna setVariable [FIELDLINK_QVAR(radios,boosterItem),_item,true];
    [{format ["Fieldlink booster deployed: %1 -> %2",_item,_objectClass]}] call FIELDLINK_FUNC(main,rptLog);
    _antenna setVariable [FIELDLINK_QVAR(radios,boosterDeployed),true,true];
    FIELDLINK_VAR(radios,boosters) pushBack _antenna;
    publicVariable FIELDLINK_QVAR(radios,boosters);
    ["Fieldlink: booster deployed. Carried radios within 50 m have double range."] call _notice;
};
if (isNull _target || {!(_target in FIELDLINK_VAR(radios,boosters))} || {!([_unit,_target] call FIELDLINK_FUNC(radios,boosterAvailable))}) exitWith {};
// Claim and remove the object before returning the item: simultaneous collapse requests cannot duplicate it.
private _position = getPosATL _target;
_item = _target getVariable [FIELDLINK_QVAR(radios,boosterItem),FIELDLINK_BOOSTER_ITEM];
FIELDLINK_VAR(radios,boosters) deleteAt (FIELDLINK_VAR(radios,boosters) find _target);
_target setVariable [FIELDLINK_QVAR(radios,boosterDeployed),false,true];

publicVariable FIELDLINK_QVAR(radios,boosters);
private _count = {_x == _item} count items _unit;
if (_unit canAdd _item) then {_unit addItem _item;};
if (({_x == _item} count items _unit) > _count) then {
    if (!isNil "fieldlink_fnc_emp_convert") then {[_target,"*",_unit,_item] call fieldlink_fnc_emp_convert;};
    ["Fieldlink: booster returned to inventory."] call _notice;
} else {
    private _holder = createVehicle ["GroundWeaponHolder",_position,[],0,"CAN_COLLIDE"];
    _holder addItemCargoGlobal [_item,1];
    if (!isNil "fieldlink_fnc_emp_convert") then {[_target,"*",_holder,_item] call fieldlink_fnc_emp_convert;};
    ["Fieldlink: inventory full. Booster placed on the ground."] call _notice;
};

deleteVehicle _target;
