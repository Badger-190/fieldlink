#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
private _items = if (_object isKindOf "CAManBase") then {items _object + assignedItems _object + weapons _object + primaryWeaponItems _object + handgunItems _object + secondaryWeaponItems _object + [backpack _object]} else {itemCargo _object + weaponCargo _object + backpackCargo _object};
if (_object isKindOf "CAManBase") then {_items append ([_object] call FIELDLINK_FUNC(radios,inventory));};
if (_object getVariable ["fieldlink_beacon_stored",false]) then {_items pushBack (_object getVariable ["fieldlink_beacon_storedClass","fieldlink_rescue_beacon"]);};
(_items select {_x != ""}) arrayIntersect _items
