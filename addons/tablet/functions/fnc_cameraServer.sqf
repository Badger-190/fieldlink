#include "\z\fieldlink\addons\main\script_function.hpp"
// Called by the authenticated tablet dispatcher, never remotely registered.
params ["_unit","_payload"];
_payload params [["_mode","list",[""]],["_id","",[""]]];
if (_mode == "list") exitWith {
 private _rows = [];
 {
  if ([_unit,_x] call fieldlink_fnc_tablet_cameraAllowed) then {
   private _duties = _x getVariable ["fieldlink_tablet_duties",[]];
   private _team = -1;
   if (count _duties == 5 && {(_duties select 0) == (group _unit getVariable ["fieldlink_tablet_squadOwner",""])}) then {_team = _duties select 1;};
   _rows pushBack [netId _x,(name _x) select [0,64],_team,_x == _unit];
  };
 } forEach ((units group _unit) select [0,128]);
 ["cameras",_rows] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
};
if (_mode == "watch" && {count _id <= 100}) then {
 private _source = objectFromNetId _id;
 if (!([_unit,_source] call fieldlink_fnc_tablet_cameraAllowed)) then {_source = objNull;};
 ["camera",[_id,_source]] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit];
};
