#include "\z\fieldlink\addons\main\script_function.hpp"
// Inventory events move fault state with gear. Identical unnumbered copies share a conservative class fault.
params [["_unit",objNull,[objNull]],["_container",objNull,[objNull]],["_item","",[""]],["_take",false,[true]],["_retry",0,[0]]];
if (!isServer || {isNull _unit} || {isNull _container} || {!(_item isEqualType "")} || {!(_take isEqualType true)}) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != owner _unit}) exitWith {};
if (_unit distance _container > 10 && {vehicle _unit != _container}) exitWith {};
// Worn containers hold inventory while their unit owns class-level faults.
private _wearer = (missionNamespace getVariable ["fieldlink_emp_affected",[]]) select {_x isKindOf "CAManBase" && {_container in [uniformContainer _x,vestContainer _x,unitBackpack _x]}};
if (_wearer isNotEqualTo []) then {_container = _wearer select 0;};
private _source = [_unit,_container] select _take;
private _target = [_container,_unit] select _take;
private _sourceRows = +(_source getVariable ["fieldlink_emp_outages",[]]);
private _matching = _sourceRows select {(_x select 0) == _item && {(_x select 1)<0 || {(_x select 1)>serverTime}}};
if (_matching isEqualTo []) exitWith {};
private _targetItems = [_target] call FIELDLINK_FUNC(emp,items);
if (!(_item in _targetItems)) exitWith {
 if (_retry < 8) then {[{_this call FIELDLINK_FUNC(emp,transfer);},[_unit,_container,_item,_take,_retry+1],0.25] call CBA_fnc_waitAndExecute;};
};
{
 private _row = _x;
 private _rows = +(_target getVariable ["fieldlink_emp_outages",[]]);
 private _index = _rows findIf {(_x select 0) == _item && {(_x select 1)<0 || {(_x select 1)>serverTime}}};
 private _old = if (_index < 0) then {[]} else {_rows select _index};
 private _seconds = if ((_row select 1)<0) then {0} else {((_row select 1)-serverTime) max 0.01};
 private _merged = [_old,_item,_row select 2,_seconds,_row select 3,serverTime] call FIELDLINK_FUNC(emp,merge);
 if (_index < 0) then {_rows pushBack _merged;} else {_rows set [_index,_merged];};
 _target setVariable ["fieldlink_emp_outages",_rows,true];
 fieldlink_emp_affected pushBackUnique _target;
} forEach _matching;
if (!(_item in ([_source] call FIELDLINK_FUNC(emp,items)))) then {_source setVariable ["fieldlink_emp_outages",_sourceRows select {(_x select 0) != _item},true];};
[{format ["Fieldlink EMP transfer: item=%1 from=%2 to=%3",_item,typeOf _source,typeOf _target]}] call FIELDLINK_FUNC(main,rptLog);
