#include "\z\fieldlink\addons\main\script_function.hpp"
// Provider callback: [display, screen, message, argument-array, native root control].
disableSerialization;
params ["_mode","_target",["_data",[]]];
if (_mode == "create") exitWith {
 _data params ["_screen","_id","_rect","_view"];
 private _fn = ["nativeFunction",_screen] call FIELDLINK_FUNC(main,uiProvider);
 if (_fn == "") exitWith {controlNull};
 private _c = _target ctrlCreate ["RscControlsGroupNoScrollbars",_id];
 _c ctrlSetPosition _rect;_c ctrlCommit 0;
 _c setVariable ["view",_view];_c setVariable ["fieldlink_nativeScreen",_screen];_c setVariable ["fieldlink_nativeFunction",_fn];
 private _surfaces = (_target getVariable ["fieldlink_nativeSurfaces",[]]) select {!isNull _x};
 _surfaces pushBack _c;_target setVariable ["fieldlink_nativeSurfaces",_surfaces];
 if (!(_target getVariable ["fieldlink_nativeUnload",false])) then {
  _target setVariable ["fieldlink_nativeUnload",true];
  _target displayAddEventHandler ["Unload",{{["destroy",_x] call FIELDLINK_FUNC(main,uiSurface);} forEach ((_this select 0) getVariable ["fieldlink_nativeSurfaces",[]]);}];
 };
 private _ok = ["message",_c,["create",[_rect,_view]]] call FIELDLINK_FUNC(main,uiSurface);
 if (!_ok || {isNull _c}) exitWith {controlNull};
 // Complete stock construction before delivering the first state snapshot.
 [{disableSerialization;params ["_c","_screen"];if (isNull _c || {_c getVariable ["fieldlink_nativeFailed",false]}) exitWith {};
  if (_screen == "Tablet") then {["ready",_c] call FIELDLINK_FUNC(tablet,web);} else {["event",ctrlParent _c,["ready",0]] call FIELDLINK_FUNC(phone,web);};
 },[_c,_screen]] call CBA_fnc_execNextFrame;
 _c
};
if (isNull _target) exitWith {false};
private _fn = _target getVariable ["fieldlink_nativeFunction",""];
if (_fn == "") exitWith {false};
private _screen = _target getVariable ["fieldlink_nativeScreen",""];
private _display = ctrlParent _target;
if (_mode == "destroy") exitWith {
 _target setVariable ["fieldlink_nativeFunction",""];
 try {[_display,_screen,"destroy",[],_target] call (missionNamespace getVariable [_fn,{}]);} catch {[{"Fieldlink native UI cleanup failed"}] call FIELDLINK_FUNC(main,rptLog);};true
};
if (_mode != "message" || {_target getVariable ["fieldlink_nativeFailed",false]}) exitWith {false};
if (_target getVariable ["fieldlink_nativeBusy",false]) exitWith {false};
_data params ["_message","_args"];
private _ok = false;
_target setVariable ["fieldlink_nativeBusy",true];
try {_ok = [_display,_screen,_message,_args,_target] call (missionNamespace getVariable [_fn,{false}]);} catch {_ok=false;};
if (isNull _target) exitWith {false};
_target setVariable ["fieldlink_nativeBusy",false];
if (isNil "_ok") then {_ok=false;};
if (_ok isEqualTo true) exitWith {true};
_target setVariable ["fieldlink_nativeFailed",true];
missionNamespace setVariable ["fieldlink_uiStock"+_screen,true];
[{format ["Fieldlink %1 native UI failed on %2; restoring HTML",_screen,_message]}] call FIELDLINK_FUNC(main,rptLog);
if (_message == "create") exitWith {["destroy",_target] call FIELDLINK_FUNC(main,uiSurface);ctrlDelete _target;false};
// Defer replacement until the caller finishes its current update.
[{
 disableSerialization;params ["_c","_screen"];
 if (isNull _c) exitWith {};
 private _d=ctrlParent _c;private _rect=ctrlPosition _c;private _id=ctrlIDC _c;private _view=_c getVariable ["view",""];
 ["destroy",_c] call FIELDLINK_FUNC(main,uiSurface);ctrlDelete _c;
 if (_screen == "Tablet") then {["create",[_id,_rect,_view]] call FIELDLINK_FUNC(tablet,web);} else {["create",_d,_rect] call FIELDLINK_FUNC(phone,web);};
},[_target,_screen]] call CBA_fnc_execNextFrame;
false
