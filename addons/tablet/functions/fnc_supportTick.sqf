#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer) exitWith {};
{
 private _r = _x; private _state = _r select 9;
 if (!(_state in ["Completed","Cancelled","Unable"])) then {
  private _providers = allPlayers select {getPlayerUID _x == (_r select 4) && {side group _x == (_r select 1)} && {[_x,_r select 6] call FIELDLINK_FUNC(tablet,supportProvider)}};
  private _changed = false;
  if (_providers isEqualTo []) then {
   if (!(_r select 16)) then {
    _r set [16,true]; _changed = true;
    if (count (_r select 13) < 64) then {(_r select 13) pushBack [serverTime,"System","Provider unavailable; cancel or reassign",[]];};
    [_r select 1,[_r select 2],"Support","Provider unavailable; cancel or reassign",_r select 0] call FIELDLINK_FUNC(tablet,supportNotify);
   };
  } else {
   if (_r select 16) then {_r set [16,false]; _changed = true;};
   private _p = _providers select 0;
   if ((_r select 6) in ["CAS","Medevac","Transport","Air Resupply"] && {_state in ["Accepted","En route"]} && {vehicle _p isKindOf "Air"} && {driver vehicle _p == _p}) then {
    private _point = (_r select 7) select ((parseNumber ((_r select 6) == "CAS" && {_r select 14})));
    private _next = (["En route","On station"] select (_p distance2D _point <= 2000));
    if (_next != _state) then {_r set [9,_next]; _changed = true;
     if (count (_r select 13) < 64) then {(_r select 13) pushBack [serverTime,"System",_next,[]];};
     [_r select 1,[_r select 2],name _p,_next,_r select 0] call FIELDLINK_FUNC(tablet,supportNotify);
    };
   };
  };
  if (_changed) then {fieldlink_tablet_supportRevision = fieldlink_tablet_supportRevision+1; _r set [11,fieldlink_tablet_supportRevision];};
 };
} forEach fieldlink_tablet_supportRecords;
