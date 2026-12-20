#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_source","_sourceKey","_target","_targetKey"];
if (!isServer || {isNull _source} || {isNull _target}) exitWith {};
private _rows = +(_source getVariable ["fieldlink_emp_outages",[]]);
private _match = _rows select {(_x select 0) == _sourceKey && {(_x select 1)<0 || {(_x select 1)>serverTime}}};
{
 private _seconds = if ((_x select 1)<0) then {0} else {(_x select 1)-serverTime};
 [_target,_targetKey,[0,_x select 2,_seconds,"equipment"],_x select 3] call FIELDLINK_FUNC(emp,apply);
} forEach _match;
if (!(_sourceKey in ([_source] call FIELDLINK_FUNC(emp,items)))) then {_source setVariable ["fieldlink_emp_outages",_rows select {(_x select 0) != _sourceKey},true];};
