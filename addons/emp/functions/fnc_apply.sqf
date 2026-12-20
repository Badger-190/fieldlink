#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object","_key","_profile","_strength"];
if (!isServer || {isNull _object}) exitWith {};
if (_object isKindOf "CAManBase" && {_key != "*"}) then {
 private _backpack = unitBackpack _object;
 if (!isNull _backpack && {_key == typeOf _backpack || {_key == (_backpack getVariable ["fieldlink_radios_identity",""])}}) then {_object = _backpack;_key = "*";};
};
_profile params ["_resistance","_type","_time","_category"];
private _rows = +(_object getVariable ["fieldlink_emp_outages",[]]);
private _index = _rows findIf {(_x select 0) == _key};
private _old = if (_index < 0) then {[]} else {_rows select _index};
private _row = [_old,_key,_type,_time,_strength,serverTime] call FIELDLINK_FUNC(emp,merge);
if (_index < 0) then {_rows pushBack _row;} else {_rows set [_index,_row];};
_object setVariable ["fieldlink_emp_outages",_rows,true];
if (getNumber (configFile >> "CfgWeapons" >> _key >> "fieldlink_radios_item") == 1 && {!([_key] call FIELDLINK_FUNC(radios,isPrototype))}) then {
 private _faults = missionNamespace getVariable ["fieldlink_emp_radioFaults",createHashMap];_faults set [_key,_row];missionNamespace setVariable ["fieldlink_emp_radioFaults",_faults,true];
};
fieldlink_emp_affected pushBackUnique _object;

if (_key == "*" && {_old isEqualTo []} && {_category != "equipment"}) then {
 private _disabled = equipmentDisabled _object;
 _object setVariable ["fieldlink_emp_beforeEquipment",_disabled,true];
 _object disableTIEquipment true;_object disableNVGEquipment true;
 if (_type == "repair") then {
  private _damage = getAllHitPointsDamage _object;
  private _names = _damage param [0,[]];private _values = _damage param [2,[]];private _hits = [];
  {
   private _name = toLower _x;
   if ((["engine","avionics","battery"] findIf {_x in _name}) >= 0) then {_hits pushBack [_forEachIndex,_values select _forEachIndex];};
  } forEach _names;
  _object setVariable ["fieldlink_emp_repairHits",_hits,true];
  _object setVariable ["fieldlink_emp_damageAt",serverTime];
  _object setVariable ["fieldlink_emp_damageApplied",false,true];
  [_object,_hits] remoteExecCall [FIELDLINK_QFUNC(emp,damageLocal),_object];
 };
};
["fieldlink_emp_disabled",[_object,_key,_row]] call CBA_fnc_globalEvent;
[{format ["Fieldlink EMP disabled: object=%1 item=%2 recovery=%3 deadline=%4 strength=%5",typeOf _object,_key,_type,_row select 1,_strength]}] call FIELDLINK_FUNC(main,rptLog);
