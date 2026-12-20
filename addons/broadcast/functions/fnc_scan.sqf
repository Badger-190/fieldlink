#include "\z\fieldlink\addons\main\script_function.hpp"
// Snapshot only. Called by the listener's Scan button, never a periodic worker.
params ["_receiver",["_stations",[]]];
private _frequencies=[];private _rows=[];
if (isNull _receiver) exitWith {[_frequencies,_rows]};
{
 if (!isNull _x) then {
  private _p=_x getVariable ["fieldlink_broadcast_profile",["",100,5000,false,true]];
  if ((_p select 0)!="" && {_receiver distance _x<=(_p select 2)}) then {
   _frequencies pushBack (_p select 1);
   _rows pushBack format ["%1 | %2 MHz",_p select 0,_p select 1];
  };
 };
} forEach _stations;
[_frequencies,_rows]
