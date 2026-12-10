#include "..\script_component.hpp"
params ["_logic"];
if (!isServer || {is3DEN} || {isNull _logic} || {_logic getVariable ["registered",false]}) exitWith {};
_logic setVariable ["registered",true];
private _rows = parseSimpleArray (_logic getVariable ["Channels","[]"]);
if (isNil "fieldlink_radios_presets") then {fieldlink_radios_presets = createHashMap;};
{
 if (_x isEqualType [] && {count _x == 3} && {(_x select 0) != ""}) then {
  _x params ["_name","_frequency","_code"];
  private _r = [[_name,_frequency,"",_logic getVariable ["Audience",0],["0000",_code] select (_code != ""),_code != ""]] call FIELDLINK_FUNC(radios,presetValidate);
  if (_r isEqualTo []) then {diag_log format ["Fieldlink Radio Net Plan: rejected invalid row %1",_forEachIndex+1];} else {
   if (count fieldlink_radios_presets < 128) then {
    fieldlink_radios_presetNext = (missionNamespace getVariable ["fieldlink_radios_presetNext",0])+1;
    fieldlink_radios_presets set [str fieldlink_radios_presetNext,_r];
    fieldlink_radios_presetRevision = (missionNamespace getVariable ["fieldlink_radios_presetRevision",0])+1;
   };
  };
 };
} forEach _rows;
