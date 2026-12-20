#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_attacker"];
if (!local _unit || {_unit != player} || {isNull _attacker} || {_unit == _attacker} || {!alive _unit}) exitWith {};
if ((side group _unit) getFriend (side group _attacker) >= 0.6) exitWith {};
if (diag_tickTime-(_unit getVariable ["fieldlink_tablet_fireReportAt",-10]) < 5) exitWith {};
_unit setVariable ["fieldlink_tablet_fireReportAt",diag_tickTime];
["incomingFire",[_attacker]] call fieldlink_fnc_tablet_request;
