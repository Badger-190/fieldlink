#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params [["_mode","hook"],["_event",[]]];
private _names = [FIELDLINK_QVAR(radios,primaryPTT),FIELDLINK_QVAR(radios,additionalPTT),FIELDLINK_QVAR(radios,longPrimaryPTT),FIELDLINK_QVAR(radios,longAdditionalPTT)];
if (_mode == "reset") exitWith {{[_forEachIndex,false] call FIELDLINK_FUNC(radios,ptt);} forEach _names;false};
if (_mode == "unload") exitWith {
    private _display = _event select 0;
    {private _held = uiNamespace getVariable [_x+"Input",[]];if (_held isNotEqualTo [] && {(_held select 0) isEqualTo _display}) then {[_forEachIndex,false] call FIELDLINK_FUNC(radios,ptt);};} forEach _names;
    false
};
if (_mode in ["down","up"]) exitWith {
    _event params ["_display","_key",["_shift",false],["_ctrl",false],["_alt",false]];
    {
        private _slot = _forEachIndex;
        if (_mode == "up") then {
            // Release by physical key, even after modifiers changed or a rebind.
            private _held = uiNamespace getVariable [_x+"Input",[]];
            if (_held isNotEqualTo [] && {(_held select 1) == _key}) then {[_slot,false] call FIELDLINK_FUNC(radios,ptt);};
        } else {
            private _action = ["primaryPTT","additionalPTT","longPrimaryPTT","longAdditionalPTT"] select _slot;
            private _entry = [FIELDLINK_NAME,_action] call CBA_fnc_getKeybind;
            if (!isNil "_entry" && {[_key,[_shift,_ctrl,_alt],_entry select 8] call FIELDLINK_FUNC(radios,pttKeyMatch)}) then {[_slot,true,_event] call FIELDLINK_FUNC(radios,ptt);};
        };
    } forEach _names;
    // Keep unrelated UI input and ACE action handling intact.
    false
};
{
    if !(_x getVariable [FIELDLINK_QVAR(radios,pttHooked),false]) then {
        _x setVariable [FIELDLINK_QVAR(radios,pttHooked),true];
        _x displayAddEventHandler ["KeyDown",{["down",_this] call FIELDLINK_FUNC(radios,pttUi)}];
        _x displayAddEventHandler ["KeyUp",{["up",_this] call FIELDLINK_FUNC(radios,pttUi)}];
        _x displayAddEventHandler ["MouseButtonDown",{params ["_d","_button","","","_shift","_ctrl","_alt"];["down",[_d,FIELDLINK_KEY_MOUSE_BASE+_button,_shift,_ctrl,_alt]] call FIELDLINK_FUNC(radios,pttUi)}];
        _x displayAddEventHandler ["MouseButtonUp",{params ["_d","_button"];["up",[_d,FIELDLINK_KEY_MOUSE_BASE+_button]] call FIELDLINK_FUNC(radios,pttUi)}];
        _x displayAddEventHandler ["Unload",{["unload",_this] call FIELDLINK_FUNC(radios,pttUi)}];
    };
} forEach allDisplays;
if (call FIELDLINK_FUNC(radios,pttBlocked)) then {["reset"] call FIELDLINK_FUNC(radios,pttUi);};
false
