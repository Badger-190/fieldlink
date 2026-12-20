#include "\z\fieldlink\addons\main\script_function.hpp"
FIELDLINK_EXTENSION callExtension "stop";
addMissionEventHandler ["Ended", {FIELDLINK_EXTENSION callExtension "stop";}];
addMissionEventHandler ["MPEnded", {FIELDLINK_EXTENSION callExtension "stop";}];
if (isServer) then {
    [{[objNull,"tick"] call FIELDLINK_FUNC(voice,infantryPhoneServer);},.25] call CBA_fnc_addPerFrameHandler;
    FIELDLINK_VAR(voice,sessions) = createHashMap;
    FIELDLINK_VAR(voice,serverPort) = round FIELDLINK_VAR(voice,port);
    FIELDLINK_VAR(voice,serverHost) = FIELDLINK_VAR(voice,host);
    private _result = FIELDLINK_EXTENSION callExtension format ["server %1", FIELDLINK_VAR(voice,serverPort)];
    private _musicPort = if (FIELDLINK_VAR(voice,serverPort) < 65535) then {FIELDLINK_VAR(voice,serverPort)+1} else {65534};
    private _musicResult = FIELDLINK_EXTENSION callExtension format ["music_server %1",_musicPort];
    if (_musicResult != "OK") then {[{("Fieldlink music relay: "+_musicResult)}] call FIELDLINK_FUNC(main,rptLog);};
    [{format ["Fieldlink voice server: %1", _result]}] call FIELDLINK_FUNC(main,rptLog);
    [{
        private _perfAt=diag_tickTime;
        private _remove = [];
        {
            private _unit = _y;
            if (isNull _unit || {!isPlayer _unit} || {str owner _unit != _x}) then {
                FIELDLINK_EXTENSION callExtension format ["revoke %1", _x];
                _remove pushBack _x;
            } else {
                if (!FIELDLINK_VAR(voice,allowDebug)) then {FIELDLINK_EXTENSION callExtension format ["debug %1 0", _x];};
                [_unit,_x] call FIELDLINK_FUNC(voice,zeusServer);
                private _position = eyePos _unit;
                ([_unit] call FIELDLINK_FUNC(voice,infantryPhoneProfile)) params ["_vehicle","_cabin","_exposed"];
                private _vehicleId = if (isNull _vehicle) then {"-"} else {netId _vehicle;};
                private _level = _unit getVariable [FIELDLINK_QVAR(voice,serverLevel), FIELDLINK_VOICE_DEFAULT_LEVEL];
                private _policy = [_unit,_level] call FIELDLINK_FUNC(voice,communication);
                private _active = alive _unit && {serverTime - (_unit getVariable [FIELDLINK_QVAR(voice,lastReport), -100]) < 2} && {_unit getVariable [FIELDLINK_QVAR(voice,clientEnabled), false]};
                private _ic = [_unit] call FIELDLINK_FUNC(voice,intercomProfile);
                FIELDLINK_EXTENSION callExtension format ["peer %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12 %13 %14 %15 %16 %17", _x, _position select 0, _position select 1, _position select 2, FIELDLINK_VOICE_RANGES select (_policy select 4), [0,1] select _active,[0,1] select (_policy select 0),[0,1] select (_policy select 1),[0,1] select (_policy select 2),_vehicleId,_cabin,[0,1] select _exposed,_ic select 0,parseNumber (_ic select 1),parseNumber (_ic select 2),1,parseNumber (_ic select 4)];
            };
        } forEach FIELDLINK_VAR(voice,sessions);
        {FIELDLINK_VAR(voice,sessions) deleteAt _x;} forEach _remove;
        ["voice_server",_perfAt] call FIELDLINK_FUNC(main,timing);
    }, 0.1] call CBA_fnc_addPerFrameHandler;
};
if (!hasInterface) exitWith {};
FIELDLINK_VAR(voice,level) = FIELDLINK_VOICE_DEFAULT_LEVEL;
FIELDLINK_VAR(voice,muted) = false;
FIELDLINK_VAR(voice,nextRequest) = 0;
FIELDLINK_VAR(voice,nextReport) = 0;
FIELDLINK_VAR(voice,occlusionCache) = createHashMap;
FIELDLINK_VAR(voice,clientStarted) = false;
FIELDLINK_VAR(voice,lastError) = "";
FIELDLINK_VAR(voice,wasConnected) = false;
FIELDLINK_VAR(voice,lastDevices) = [FIELDLINK_VAR(voice,inputDevice), FIELDLINK_VAR(voice,outputDevice)];
FIELDLINK_VAR(voice,debugActive) = false;
FIELDLINK_VAR(voice,debugUntil) = 0;
FIELDLINK_VAR(voice,debugPending) = 0;
FIELDLINK_VAR(voice,debugMarker) = "";
FIELDLINK_VAR(voice,debugRecording) = false;
FIELDLINK_VAR(voice,debugObject) = objNull;
[FIELDLINK_VOICE_CATEGORY, "debugSpeaker", "Start/stop debug speaker test", {call FIELDLINK_FUNC(voice,debugToggle)}, {}, [FIELDLINK_KEY_F9, [true,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY, "volumeUp", "Increase speaking volume", {[1] call FIELDLINK_FUNC(voice,changeLevel)}, {}, [FIELDLINK_KEY_WHEEL_UP, [false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY, "volumeDown", "Decrease speaking volume", {[-1] call FIELDLINK_FUNC(voice,changeLevel)}, {}, [FIELDLINK_KEY_WHEEL_DOWN, [false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY, "muteMicrophone", "Toggle microphone mute", {
    FIELDLINK_VAR(voice,muted) = !FIELDLINK_VAR(voice,muted);
    hintSilent (["Fieldlink microphone active", "Fieldlink microphone muted"] select FIELDLINK_VAR(voice,muted));
    true
}, {}, [FIELDLINK_KEY_M, [true,true,false]]] call CBA_fnc_addKeybind;
[{private _perfAt=diag_tickTime;_this call FIELDLINK_FUNC(voice,tick);["voice_tick",_perfAt] call FIELDLINK_FUNC(main,timing);}, 0.1] call CBA_fnc_addPerFrameHandler;

[{private _perfAt=diag_tickTime;_this call FIELDLINK_FUNC(voice,infantryPhoneClient);["voice_infantryPhoneClient",_perfAt] call FIELDLINK_FUNC(main,timing);},.5] call CBA_fnc_addPerFrameHandler;

[FIELDLINK_VOICE_CATEGORY,"intercomAll","Intercom: talk to crew and passengers",{["all",true] call FIELDLINK_FUNC(voice,intercomClient)},{["all",false] call FIELDLINK_FUNC(voice,intercomClient)},[FIELDLINK_KEY_SPACE,[true,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY,"intercomToggle","Intercom: connect / disconnect headset",{["toggle"] call FIELDLINK_FUNC(voice,intercomClient)},{},[0,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY,"intercomVolumeUp","Intercom: volume up",{["volumeUp"] call FIELDLINK_FUNC(voice,intercomClient)},{},[0,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_VOICE_CATEGORY,"intercomVolumeDown","Intercom: volume down",{["volumeDown"] call FIELDLINK_FUNC(voice,intercomClient)},{},[0,[false,false,false]]] call CBA_fnc_addKeybind;

if (hasInterface) then {
 [{[] call FIELDLINK_FUNC(voice,lipTick);},.1] call CBA_fnc_addPerFrameHandler;
 addMissionEventHandler ["Ended",{"reset" call FIELDLINK_FUNC(voice,lipTick);}];
 addMissionEventHandler ["MPEnded",{"reset" call FIELDLINK_FUNC(voice,lipTick);}];
};
