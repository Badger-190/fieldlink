#include "\z\fieldlink\addons\main\script_function.hpp"
if (is3DEN) exitWith {};
if (isServer) then {
 // Initial objects plus future scripted spawns, without a repeated world scan.
 [] spawn {{[_x] call FIELDLINK_FUNC(emp,register);uiSleep 0.001;} forEach (allMissionObjects "All");};
 addMissionEventHandler ["EntityCreated",{params ["_entity"];if (getNumber (configOf _entity >> "lf_isEMP") == 1) then {[{_this call FIELDLINK_FUNC(emp,register);},[_entity]] call CBA_fnc_execNextFrame;};}];
 fieldlink_emp_affected = [];if (isNil "fieldlink_emp_modules") then {fieldlink_emp_modules = [];};fieldlink_emp_worker = scriptNull;
 ["fieldlink_hacking_event",{
  params ["_target","_event"];
  if (_event != "success") exitWith {};
  {if (_target in synchronizedObjects _x || {(synchronizedObjects _x findIf {(_x getVariable ["fieldlink_hacking_target",objNull]) == _target}) >= 0}) then {[_x] call FIELDLINK_FUNC(emp,activate);};} forEach fieldlink_emp_modules;
 }] call CBA_fnc_addEventHandler;
 [{
  if (scriptDone fieldlink_emp_worker) then {fieldlink_emp_worker = [] spawn FIELDLINK_FUNC(emp,tick);};
  {
   private _module = _x;
   private _triggers = synchronizedObjects _module select {_x isKindOf "EmptyDetector"};
   private _active = (_triggers findIf {triggerActivated _x}) >= 0;
   if (_active && {!(_module getVariable ["fieldlink_emp_triggered",false])}) then {[_module] call FIELDLINK_FUNC(emp,activate);};
   _module setVariable ["fieldlink_emp_triggered",_active];
  } forEach fieldlink_emp_modules;
 },0.5] call CBA_fnc_addPerFrameHandler;
};
[FIELDLINK_FUNC(emp,localTick),0.25] call CBA_fnc_addPerFrameHandler;
[{"Fieldlink EMP initialized: scheduled outages, native audio unchanged"}] call FIELDLINK_FUNC(main,rptLog);
