#include "\z\fieldlink\addons\main\script_function.hpp"
// Resolve existing local subjects, retaining their exact engine identifiers.
params ["_subjects",["_intelLabel","Intel"]];
private _names = [];
{
 if (_x isEqualType [] && {count _x >= 2}) then {
  _x params ["_name","_label"];
  if (_name isEqualType "" && {_label isEqualType ""} && {_name != ""}) then {
   if (toLower _name in ["bis_fnc_initintelobject","intel"] || {toLower _label == toLower _intelLabel} || {toLower _label == "intel"}) then {_names pushBackUnique _name;};
  };
 };
} forEach _subjects;
_names
