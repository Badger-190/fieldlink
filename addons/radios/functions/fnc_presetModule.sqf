#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic"];
if (!isServer || {is3DEN} || {isNull _logic} || {_logic getVariable ["registered",false]}) exitWith {};
_logic setVariable ["registered",true];
private _rows = parseSimpleArray (_logic getVariable ["Channels","[]"]);
if (isNil "fieldlink_radios_presets") then {fieldlink_radios_presets = createHashMap;};
{
 if (_x isEqualType [] && {count _x in [3,5]} && {(_x select 0) != ""}) then {
  _x params ["_name","_frequency","_code"];
  private _data = [_name,_frequency,"",_logic getVariable ["Audience",0],["0000",_code] select (_code != ""),_code != ""];
  if (count _x == 5 && {(_x select 3) != ""}) then {private _codeA = _x select 4;_data append [_x select 3,["0000",_codeA] select (_codeA != ""),_codeA != ""];};
  private _r = [_data] call FIELDLINK_FUNC(radios,presetValidate);
  if (_r isEqualTo []) then {[{format ["Fieldlink Radio Net Plan: rejected invalid row %1",_forEachIndex+1]}] call FIELDLINK_FUNC(main,rptLog);} else {
   if (count fieldlink_radios_presets < 128) then {
    fieldlink_radios_presetNext = (missionNamespace getVariable ["fieldlink_radios_presetNext",0])+1;
    fieldlink_radios_presets set [str fieldlink_radios_presetNext,_r];
    fieldlink_radios_presetRevision = (missionNamespace getVariable ["fieldlink_radios_presetRevision",0])+1;
   };
  };
 };
} forEach _rows;
