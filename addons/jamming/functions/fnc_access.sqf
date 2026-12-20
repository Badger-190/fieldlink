#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_obj",["_limit",4]];
if (!isNull (_obj getVariable ["fieldlink_jamming_mover",objNull])) exitWith {false};
if (!([_unit,_obj,_limit] call fieldlink_fnc_jamming_near)) exitWith {false};
if ((_unit getVariable ["fieldlink_jamming_unlock",objNull]) isEqualTo _obj) exitWith {true};
private _side = _obj getVariable ["fieldlink_jamming_side",-1];
if (_side == -2) exitWith {([west,east,independent,civilian] find (side group _unit)) >= 0};
if (_side < 0 || {_side > 3}) exitWith {false};
(side group _unit) getFriend ([west,east,independent,civilian] select _side) >= 0.6
