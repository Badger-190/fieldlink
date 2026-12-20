#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_role"];
private _index = ["Battlefield Commander","Platoon Leader","Squad Leader"] find _role;
if (_index < 0) exitWith {false};
private _key = ["commander","platoon","squad"] select _index;private _default = ["1","4","12"] select _index;
private _limit = [missionNamespace getVariable ["fieldlink_tablet_"+_key+"Limit",_default],missionNamespace getVariable ["fieldlink_tablet_"+_key+"Unlimited",_index > 0]] call FIELDLINK_FUNC(tablet,limit);
private _count = 0;private _uid = getPlayerUID _unit;private _side = side group _unit;
{_y params ["_p","_s","_r"];if (_x != _uid && {_s == _side} && {_r == _role} && {!isNull _p} && {alive _p} && {isPlayer _p} && {side group _p == _side} && {([_p,"Tablet"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {_count = _count+1;};} forEach fieldlink_tablet_sessions;
_limit >= 0 && {_count >= _limit}
