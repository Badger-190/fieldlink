#include "\z\fieldlink\addons\main\script_function.hpp"
// Native controls use exactly the same validated event boundary as browser documents.
disableSerialization;
params ["_control","_event"];
if (isNull _control || {!(_event isEqualType [])} || {count _event != 2} || {_control getVariable ["fieldlink_nativeFailed",false]}) exitWith {false};
private _screen=_control getVariable ["fieldlink_nativeScreen",""];
private _d=ctrlParent _control;
if (_control getVariable ["fieldlink_nativeFunction",""] == "") exitWith {false};
if (_screen == "Tablet" && {_d == (uiNamespace getVariable ["fieldlink_tablet_display",displayNull])}) exitWith {["event",_control,_event] call FIELDLINK_FUNC(tablet,web);true};
if (_screen == "Phone" && {_d == findDisplay FIELDLINK_PHONE_IDD}) exitWith {["event",_d,_event] call FIELDLINK_FUNC(phone,web);true};
false
