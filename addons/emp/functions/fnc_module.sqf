#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_logic"];
if (!isServer || {is3DEN} || {isNull _logic}) exitWith {};
if (isNil "fieldlink_emp_modules") then {fieldlink_emp_modules = [];};
fieldlink_emp_modules pushBackUnique _logic;
_logic setVariable ["Reusable",_logic getVariable ["Reusable",false],true];
_logic setVariable ["PlayerActivation",_logic getVariable ["PlayerActivation",true],true];
if (_logic getVariable ["AutoStart",false]) then {[{[_this] call FIELDLINK_FUNC(emp,activate);},_logic,1] call CBA_fnc_waitAndExecute;};
{
 if (!(_x isKindOf "Logic") && {!(_x isKindOf "EmptyDetector")}) then {
  private _device = _x;
  if (_logic getVariable ["PlayerActivation",true]) then {
   _device setVariable ["fieldlink_emp_device",_logic,true];
   [_device] remoteExecCall [FIELDLINK_QFUNC(emp,device),0,_device];
  };
 };
} forEach synchronizedObjects _logic;
[{format ["Fieldlink EMP module registered: %1",netId _logic]}] call FIELDLINK_FUNC(main,rptLog);
