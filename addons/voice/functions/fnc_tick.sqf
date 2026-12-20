#include "\z\fieldlink\addons\main\script_function.hpp"
if (isNull player || {!isPlayer player}) exitWith {};
private _enabled = FIELDLINK_VAR(voice,enabled);
private _devices = [FIELDLINK_VAR(voice,inputDevice), FIELDLINK_VAR(voice,outputDevice)];
if (_devices isNotEqualTo FIELDLINK_VAR(voice,lastDevices)) then {
    FIELDLINK_EXTENSION callExtension format ["audio_devices %1 %2", _devices select 0, _devices select 1];
    FIELDLINK_EXTENSION callExtension ("music_device "+(_devices select 1));
    FIELDLINK_VAR(voice,lastDevices) = _devices;
};
if (!_enabled && {FIELDLINK_VAR(voice,clientStarted)}) then {
    FIELDLINK_EXTENSION callExtension "disconnect";
    FIELDLINK_VAR(voice,clientStarted) = false;
};
private _status = [false,false,false,"",0,0];
if (FIELDLINK_VAR(voice,clientStarted)) then {
    private _raw = FIELDLINK_EXTENSION callExtension "status";
    if ((_raw select [0,1]) == "[") then {_status = parseSimpleArray _raw;};
};
if (count _status != 6) exitWith {};
if ((_status select 0) != FIELDLINK_VAR(voice,wasConnected)) then {
    FIELDLINK_VAR(voice,wasConnected) = _status select 0;
    hintSilent (["Fieldlink voice disconnected", "Fieldlink local voice connected"] select (_status select 0));
};
if (_enabled && {!(_status select 0)} && {diag_tickTime >= FIELDLINK_VAR(voice,nextRequest)}) then {
    FIELDLINK_VAR(voice,nextRequest) = diag_tickTime + 5;
    if (isServer) then {
        [player] call FIELDLINK_FUNC(voice,requestSession);
    } else {
        [player] remoteExecCall [FIELDLINK_QFUNC(voice,requestSession), 2];
    };
};
private _error = _status select 3;
if (_error != "" && {_error != FIELDLINK_VAR(voice,lastError)}) then {
    hintSilent format ["Fieldlink: %1", _error];
};
FIELDLINK_VAR(voice,lastError) = _error;
private _policy = [player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication);
_policy params ["_hearing","_proximity","_radio","_controls","_level","_down"];
private _active = _enabled && {alive player};
if (FIELDLINK_VAR(voice,debugActive)) then {
    if (!_active || {_down} || {!(_status select 0)} || {!FIELDLINK_VAR(voice,allowDebug)} || {diag_tickTime >= FIELDLINK_VAR(voice,debugUntil)}) then {
        call FIELDLINK_FUNC(voice,debugCleanup);
        if (isServer) then {[player,false] call FIELDLINK_FUNC(voice,debugRequest);} else {[player,false] remoteExecCall [FIELDLINK_QFUNC(voice,debugRequest),2];};
        hintSilent "Fieldlink debug test ended. Normal microphone operation restored.";
    } else {
        if (FIELDLINK_VAR(voice,debugRecording) && {diag_tickTime >= FIELDLINK_VAR(voice,debugRecordUntil)}) then {
            FIELDLINK_VAR(voice,debugRecording) = false;
            hintSilent "Fieldlink debug: server playback is repeating at the marker. Walk around it and change speaking range. Your live microphone is suppressed until the test ends.";
            if (FIELDLINK_VAR(voice,debugRadioSlot) > 0) then {hintSilent "Fieldlink radio test: private relay playback is repeating on the original channel and code. Retune either monitored channel to test reception. Your live microphone is suppressed until the test ends.";};
        };
    };
};
["tick"] call FIELDLINK_FUNC(voice,intercomClient);
call FIELDLINK_FUNC(voice,zeusClient);
private _position = eyePos player;
([player] call FIELDLINK_FUNC(voice,infantryPhoneProfile)) params ["_vehicle","_cabin","_exposed"];
private _vehicleId = if (isNull _vehicle) then {"-"} else {netId _vehicle;};
private _direction = vectorNormalized ((positionCameraToWorld [0,0,1]) vectorDiff (positionCameraToWorld [0,0,0]));
private _range = FIELDLINK_VOICE_RANGES select _level;
if (FIELDLINK_VAR(voice,clientStarted)) then {
    private _ic = [player] call FIELDLINK_FUNC(voice,intercomProfile);
    _ic set [1,missionNamespace getVariable ["fieldlink_intercomConnected",true]];
    _ic set [2,missionNamespace getVariable ["fieldlink_intercomAll",false]];
    FIELDLINK_EXTENSION callExtension format ["state %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12 %13 %14 %15 %16 %17 %18 %19 %20 %21 %22", _position select 0, _position select 1, _position select 2, _direction select 0, _direction select 1, _direction select 2, _range, [0,1] select _active, FIELDLINK_VAR(voice,threshold), FIELDLINK_VAR(voice,gain), [1,0] select FIELDLINK_VAR(voice,muted),[0,1] select _hearing,[0,1] select _proximity,[0,1] select _radio,_vehicleId,_cabin,[0,1] select _exposed,_ic select 0,parseNumber (_ic select 1),parseNumber (_ic select 2),FIELDLINK_VAR(voice,intercomGain),parseNumber (_ic select 4)];
    // Discover new talkers promptly; the function caches expensive geometry checks.
    call FIELDLINK_FUNC(voice,updateOcclusion);
};
if (diag_tickTime >= FIELDLINK_VAR(voice,nextReport)) then {
    FIELDLINK_VAR(voice,nextReport) = diag_tickTime + 0.5;
    private _report = [player, FIELDLINK_VAR(voice,level), (_status select 2) && {_active} && {_proximity}, _enabled];
    if (isServer) then {
        _report call FIELDLINK_FUNC(voice,hearSpeech);
    } else {
        _report remoteExecCall [FIELDLINK_QFUNC(voice,hearSpeech), 2];
    };
};
