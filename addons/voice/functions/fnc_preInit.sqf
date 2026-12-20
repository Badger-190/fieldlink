#include "\z\fieldlink\addons\main\script_function.hpp"
[FIELDLINK_QVAR(voice,unconsciousMode),"LIST",["Unconscious communication","Server/mission policy. Realism: medic call then silence. Hear only: medic call then receive only. Arcade: receive and transmit, with controls locked."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"Unconsciousness"],[[0,1,2],["Realism","Hear only","Arcade"],0],1] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,medicWindow),"SLIDER",["Medic call window (seconds)","Proximity-only shouting after becoming unconscious in Realism and Hear-only modes. Zero disables the window. AI reacts only to actual speech."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"Unconsciousness"],[0,60,30,0],1] call CBA_fnc_addSetting;
if (hasInterface) then {
    {
        _x params ["_kind", "_variable", "_title"];
        private _raw = FIELDLINK_EXTENSION callExtension format ["devices %1", _kind];
        private _options = [["default"], ["Windows default"], 0];
        if ((_raw select [0,1]) == "[") then {_options = parseSimpleArray _raw;};
        [_variable, "LIST", [_title, "Client-only choice. Changes apply live with a brief audio pause, without reconnecting. Restart Arma to refresh newly attached device lists."], [FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"], _options, FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
    } forEach [["input", FIELDLINK_QVAR(voice,inputDevice), "Microphone"], ["output", FIELDLINK_QVAR(voice,outputDevice), "Playback device"]];
};
[FIELDLINK_QVAR(voice,enabled), "CHECKBOX", ["Enable local voice", "Capture and play positional speech through Fieldlink."], [FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"], true, FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,threshold), "SLIDER", ["Voice activation threshold", "Lower values activate the microphone more easily."], [FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"], [0.001, 0.1, 0.015, 3], FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,gain), "SLIDER", "Playback volume", [FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"], [0, 2, 1, 2], FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,host), "EDITBOX", ["Voice server address", "Server setting: hostname (DNS A record) or IPv4 address reachable by joining players. No https:// or port in this field. Local hosts must set their LAN or public address. Requires mission restart."], [FIELDLINK_SETTINGS_CLIENT_SERVER,"Server"], "127.0.0.1", 1, {}, true] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,port), "SLIDER", ["Voice server UDP port","Music uses the next UDP port (9989 by default). Open both ports on the server. Voice port 65535 uses music port 65534."], [FIELDLINK_SETTINGS_CLIENT_SERVER,"Server"], [1024, 65535, FIELDLINK_VOICE_PORT, 0], 1, {}, true] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,aiHearing), "CHECKBOX", "AI can hear local speech", [FIELDLINK_SETTINGS_CLIENT_SERVER,"Server"], true, 1] call CBA_fnc_addSetting;
[FIELDLINK_QVAR(voice,allowDebug), "CHECKBOX", ["Allow debug speaker tests", "Enable on the host/server to permit private microphone capture and server-returned playback. Five-second clips stay in memory and expire automatically."], [FIELDLINK_SETTINGS_DEBUG,"Voice"], false, 1] call CBA_fnc_addSetting;

[FIELDLINK_QVAR(voice,zeusMode),"LIST",["Zeus hearing mode","Client-only listening mode while Zeus is open. Your microphone and radio transmissions always stay with your character. Selected unit follows a single selected person or vehicle."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"],[[0,1,2,3],["Character only (off)","Camera proximity only + own radios","Camera proximity + Character Hearing","Camera proximity + selected unit"],1],FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;

[FIELDLINK_QVAR(voice,intercomGain),"SLIDER",["Intercom volume","Client-only headset volume. Does not change radio or proximity volume."],[FIELDLINK_SETTINGS_CLIENT_SERVER,"Client"],[0,2,1,2],FIELDLINK_SETTING_CLIENT_ONLY] call CBA_fnc_addSetting;
