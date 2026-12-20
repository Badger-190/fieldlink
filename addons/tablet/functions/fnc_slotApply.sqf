#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic","_plan"];
if (!isServer || {isRemoteExecuted} || {isNull _logic}) exitWith {[false,"server-local initialization required"]};
if (_logic getVariable ["fieldlink_slotApplied",false]) exitWith {[true,"already initialized"]};
if (!([_plan] call FIELDLINK_FUNC(tablet,slotValidate))) exitWith {[false,"invalid slot or frequency configuration"]};
_plan params ["_version","_groupRef","_branch","_slots","_channels","_sideKey"];
private _group = missionNamespace getVariable [_groupRef,grpNull];
if (!(_group isEqualType grpNull)) exitWith {[false,"group reference is not a group"]};
private _side = [west,east,resistance,civilian] select (["WEST","EAST","GUER","CIV"] find _sideKey);
if (!isNull _group && {side _group != _side}) exitWith {[false,"group side changed since configuration"]};
private _linked = synchronizedObjects _logic select {_x isKindOf "fieldlink_orbatManagerModule"};
if (count _linked > 1) exitWith {[false,"sync at most one OrBat Manager"]};
private _linkValid = true;
if (_linked isNotEqualTo []) then {
 private _config = parseSimpleArray ((_linked select 0) getVariable ["fieldlink_orbatPlan","[]"]);
 _linkValid = [_config] call FIELDLINK_FUNC(tablet,orbatValidate);
 if (_linkValid) then {_linkValid = (_config select 3 findIf {toLower (_x select 4) == toLower _groupRef || {(_x select 5 findIf {toLower (_x select 3) == toLower _groupRef}) >= 0}}) >= 0;};
};
if (!_linkValid) exitWith {[false,"group is not assigned in the linked OrBat Manager"]};
if (_linked isNotEqualTo []) then {
 private _other = _linked select 0;[_other,parseSimpleArray (_other getVariable ["fieldlink_orbatPlan","[]"])] call FIELDLINK_FUNC(tablet,orbatApply);
};
private _formation = fieldlink_tablet_orbatMission select {toLower (_x select 6) == toLower _groupRef};
if (_linked isNotEqualTo [] && {_formation isEqualTo []}) exitWith {[false,"assign this group in the linked OrBat Manager first"]};
if (_formation isNotEqualTo [] && {(_formation select 0 select 5) != _branch || {(_formation select 0 select 1) != _sideKey}}) exitWith {[false,"branch must match the OrBat formation"]};

private _existing = missionNamespace getVariable ["fieldlink_tablet_slots",[]];
if ((_existing findIf {toLower (_x select 2) == toLower _groupRef}) >= 0) exitWith {[false,"group already has a Squad Manager"]};
if ((_slots findIf {private _ref = _x select 0;(_existing findIf {toLower (_x select 1 select 0) == toLower _ref}) >= 0}) >= 0) exitWith {[false,"slot already assigned by another manager"]};
private _wrong = _slots findIf {private _u=missionNamespace getVariable [_x select 0,objNull];!(_u isEqualType objNull) || {!isNull _u && {!(_u isKindOf "CAManBase") || {group _u != _group}}}};
if (_wrong >= 0) exitWith {[false,"a slot does not belong to the configured group"]};
private _synced = synchronizedObjects _logic select {_x isKindOf "CAManBase"};
if ((_synced findIf {group _x != _group}) >= 0) exitWith {[false,"synced unit is in a different group"]};
fieldlink_tablet_slotNext = fieldlink_tablet_slotNext+1;private _id = format ["slot%1",fieldlink_tablet_slotNext];
private _presets = [];
{
 _x params ["_name","_pri","_code","_add","_addCode"];
 private _input = [_name,_pri,"",0,["0000",_code] select (_code != ""),_code != ""];
 if (_add != "") then {_input append [_add,["0000",_addCode] select (_addCode != ""),_addCode != ""];};
 _presets pushBack [_id+":"+str _forEachIndex,[_input] call FIELDLINK_FUNC(radios,presetValidate)];
} forEach _channels;
{
 // [module ID, slot row, group variable, branch, side, current object, programmer presets]
 fieldlink_tablet_slots pushBack [_id,_x,_groupRef,_branch,_side,missionNamespace getVariable [_x select 0,objNull],_presets];
} forEach _slots;
_logic setVariable ["fieldlink_slotApplied",true];
[true,format ["registered %1 slots and %2 presets for %3",count _slots,count _presets,_groupRef]]
