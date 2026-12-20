#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_order","_uid","_role","_side"];
(_order select 1) == _side && {_role == "Squad Leader"} && {_order param [14,false]} && {_uid in (_order param [15,[]])} && {!(_order select 10)}
