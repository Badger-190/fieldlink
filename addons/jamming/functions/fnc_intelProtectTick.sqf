#include "\z\fieldlink\addons\main\script_function.hpp"
{
 [_x] call fieldlink_fnc_jamming_intelProtect;
} forEach (missionNamespace getVariable ["fieldlink_hacking_targets",[]]);
if (!hasInterface || {isNull player}) exitWith {};
// Register after ACE initializes its condition registry. Never replace other conditions.
if (!(missionNamespace getVariable ["fieldlink_intel_aceGuard",false]) && {!isNil "ace_common_fnc_addCanInteractWithCondition"} && {!isNil "ace_common_InteractionConditions"}) then {
 ["fieldlink_intelObject",{
  params ["_unit","_target"];
  isNull _target || {(_target getVariable ["fieldlink_hacking_kind",""]) != "intel"}
 }] call ace_common_fnc_addCanInteractWithCondition;
 fieldlink_intel_aceGuard = true;
};
if (!(player getVariable ["fieldlink_intel_inventoryGuard",false])) then {
 player setVariable ["fieldlink_intel_inventoryGuard",true];
 player addEventHandler ["InventoryOpened",{
  params ["_unit","_container",["_secondary",objNull]];
  private _containers = [_container,_secondary];
  uiNamespace setVariable ["fieldlink_intel_openContainers",_containers];
  (_containers findIf {(_x getVariable ["fieldlink_hacking_kind",""]) == "intel"}) >= 0
 }];
};
// Also close an inventory which was already open when Zeus attached intel.
private _inventory = findDisplay 602;
if (!isNull _inventory && {((uiNamespace getVariable ["fieldlink_intel_openContainers",[]]) findIf {(_x getVariable ["fieldlink_hacking_kind",""]) == "intel"}) >= 0}) then {_inventory closeDisplay 2;};
