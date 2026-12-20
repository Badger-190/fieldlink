#include "\z\fieldlink\addons\main\script_function.hpp"
// Convert saved Radio Net Plan rows to fixed-station rows, preserving protection.
params ["_band","_rows"];
private _result = [];
{
 if (_x isEqualType [] && {count _x in [3,5]}) then {
  _x params ["_name","_pri","_code"];
  private _data = [_name,_pri,["SR","LR"] select _band,0,["0000",_code] select (_code != ""),_code != ""];
  if (count _x == 5 && {(_x select 3) != ""}) then {private _other = _x select 4;_data append [_x select 3,["0000",_other] select (_other != ""),_other != ""];};
  private _valid = [_data] call FIELDLINK_FUNC(radios,presetValidate);
  if (_valid isNotEqualTo []) then {
   private _primaryCode = ["",_valid select 4] select (_valid select 5);
   private _add = _valid param [6,_valid select 1];
   private _additionalCode = if (count _valid == 9) then {["",_valid select 7] select (_valid select 8)} else {_primaryCode};
   _result pushBackUnique [_valid select 0,(_valid select 1)/10,_add/10,_primaryCode,_additionalCode];
  };
 };
} forEach _rows;
_result
