#include "..\script_component.hpp"
// Pure personal progression: enter before leaving, reset arming across life changes.
params ["_index","_armed","_inside","_alive","_sameLife","_count"];
if (!_alive || {!_sameLife}) exitWith {[_index,false]};
if (_inside) exitWith {[_index,true]};
if (_armed && {_index < _count-1}) exitWith {[_index+1,false]};
[_index,_armed]
