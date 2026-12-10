#include "..\script_component.hpp"
params ["_unit","_type"];
if (isNull _unit || {!alive _unit} || {!isPlayer _unit} || {!("fieldlink_tablet" in items _unit)}) exitWith {false};
private _session = fieldlink_tablet_sessions getOrDefault [getPlayerUID _unit,[]];
if ((_session param [0,objNull]) != _unit || {(_session param [1,sideUnknown]) != side group _unit}) exitWith {false};
private _p = ([_unit] call FIELDLINK_FUNC(tablet,access)) select 3;
if (_type in ["Adjust Fire","Fire for Effect"]) exitWith {private _ctx = if ((_session select 3) == "Armor") then {[_unit] call FIELDLINK_FUNC(tablet,armorContext)} else {["",[]]}; "artillery" in _p && {(_ctx select 0) == "" || {(_ctx select 0) == getPlayerUID _unit}}};
if (_type == "Ground Resupply") exitWith {"logistics" in _p};
(_session select 2) in ["Pilot","Flight Commander","Squadron Commander"] && {(_session select 3) == "Air"}
