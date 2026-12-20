#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_mode","hook",[""]],["_event",[]]];
if (_mode in ["down","up"]) exitWith {
 _event params ["_display","_key",["_shift",false],["_ctrl",false],["_alt",false]];
 if (_mode == "up") then {
  if (_key == (uiNamespace getVariable ["fieldlink_intercomHeldKey",-1])) then {["all",false] call FIELDLINK_FUNC(voice,intercomClient);uiNamespace setVariable ["fieldlink_intercomHeldKey",-1];};
 } else {
  private _entry = [FIELDLINK_NAME,"intercomAll"] call CBA_fnc_getKeybind;
  if (!isNil "_entry" && {[_key,[_shift,_ctrl,_alt],_entry select 8] call FIELDLINK_FUNC(radios,pttKeyMatch)}) then {
   uiNamespace setVariable ["fieldlink_intercomHeldKey",_key];uiNamespace setVariable ["fieldlink_intercomHeldDisplay",_display];
   ["all",true] call FIELDLINK_FUNC(voice,intercomClient);
  };
 };
 false
};
if (_mode == "unload") exitWith {
 if ((_event select 0) isEqualTo (uiNamespace getVariable ["fieldlink_intercomHeldDisplay",displayNull])) then {["all",false] call FIELDLINK_FUNC(voice,intercomClient);};false
};
{
 if (!(_x getVariable ["fieldlink_intercomHook",false])) then {
  _x setVariable ["fieldlink_intercomHook",true];
  _x displayAddEventHandler ["KeyDown",{["down",_this] call FIELDLINK_FUNC(voice,intercomInput)}];
  _x displayAddEventHandler ["KeyUp",{["up",_this] call FIELDLINK_FUNC(voice,intercomInput)}];
  _x displayAddEventHandler ["MouseButtonDown",{params ["_d","_b","","","_s","_c","_a"];["down",[_d,FIELDLINK_KEY_MOUSE_BASE+_b,_s,_c,_a]] call FIELDLINK_FUNC(voice,intercomInput)}];
  _x displayAddEventHandler ["MouseButtonUp",{params ["_d","_b"];["up",[_d,FIELDLINK_KEY_MOUSE_BASE+_b]] call FIELDLINK_FUNC(voice,intercomInput)}];
  _x displayAddEventHandler ["Unload",{["unload",_this] call FIELDLINK_FUNC(voice,intercomInput)}];
 };
} forEach allDisplays;
false
