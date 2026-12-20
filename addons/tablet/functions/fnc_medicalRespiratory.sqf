#include "\z\fieldlink\addons\main\script_function.hpp"
// Fieldlink display flags, not a treatment decision or a mod's triage tag.
// Negative readings mean unavailable and must not become zero/apnea.
params ["_provider","_oxygen","_rate",["_critical",false],["_injured",false],["_katOxygenThreshold",75]];
if !(_provider in ["KAT","ACM"]) exitWith {[false,false]};
private _threshold = if (_provider == "ACM") then {80} else {_katOxygenThreshold max 0 min 100};
private _warning = ([90,91] select (_provider == "ACM"));
_critical = _critical || {_oxygen >= 0 && {(_oxygen < _threshold || {_provider == "KAT" && {_oxygen == _threshold}})}} || {_rate >= 0 && {_rate < 6}};
_injured = _injured || {_oxygen >= 0 && {_oxygen < _warning}} || {_rate >= 0 && {_rate < 11 || {_rate > 25}}};
[_critical,_injured]
