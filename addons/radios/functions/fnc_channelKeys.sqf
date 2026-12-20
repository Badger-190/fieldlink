#include "\z\fieldlink\addons\main\script_function.hpp"
// Generated handlers contain only fixed developer-owned mode/band/index values.
{
    private _kind = _x;private _long = _kind == "LR";
    {
        _x params ["_mode","_label","_key"];
        private _down = compile format ["if (dialog) exitWith {false};['%1','%2'] call fieldlink_fnc_radios_channels;true",_mode,_kind];
        [FIELDLINK_RADIO_CATEGORY,"channel"+_kind+_mode,_kind+": "+_label,_down,{false},[_key,[false,_long,true]]] call CBA_fnc_addKeybind;
    } forEach [["next","Next channel",FIELDLINK_KEY_RIGHT],["previous","Previous channel",FIELDLINK_KEY_LEFT]];
    for "_i" from 0 to 9 do {
        private _down = compile format ["if (dialog) exitWith {false};['swap','%1',%2] call fieldlink_fnc_radios_channels;true",_kind,_i];
        [FIELDLINK_RADIO_CATEGORY,format ["channel%1_%2",_kind,_i+1],format ["%1: Select channel %2",_kind,_i+1],_down,{false},[FIELDLINK_KEY_DIGITS select _i,[false,_long,true]]] call CBA_fnc_addKeybind;
    };
    for "_slot" from 0 to 1 do {
        {
            _x params ["_mode","_label","_value"];
            private _down = compile format ["if (dialog) exitWith {false};['%1','%2',%3] call fieldlink_fnc_radios_channels;true",_mode,_kind,_value];
            [FIELDLINK_RADIO_CATEGORY,format ["channel%1_%2_%3",_kind,_slot,_mode+str _forEachIndex],format ["%1 %2: %3",_kind,["PRI","ADD"] select _slot,_label],_down,{false},[-1,[false,false,false]]] call CBA_fnc_addKeybind;
        } forEach [["gain","Volume up",[_slot,.1]],["gain","Volume down",[_slot,-.1]],["ear","Cycle both / left / right ear",_slot],["priority","Toggle priority listening",_slot]];
    };
} forEach ["SR","LR"];
