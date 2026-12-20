#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface) exitWith {};
if (isRemoteExecuted && {remoteExecutedOwner != 2}) exitWith {};
if (!isRemoteExecuted && {!isServer}) exitWith {};
params [["_start", false, [true]], ["_position", [0,0,0], [[]]], ["_result", "OK", [""]], ["_radioSlot",0,[0]],["_radioIndex",0,[0]]];
call FIELDLINK_FUNC(voice,debugCleanup);
FIELDLINK_VAR(voice,debugActive) = _start;
FIELDLINK_VAR(voice,debugRecording) = _start;
FIELDLINK_VAR(voice,debugRadioSlot) = _radioSlot;
FIELDLINK_EXTENSION callExtension format ["debug_capture %1 %2 %3", [0,1] select _start,_radioSlot,_radioIndex];
if (_start) then {
    FIELDLINK_VAR(voice,debugUntil) = diag_tickTime + FIELDLINK_DEBUG_DURATION;
    FIELDLINK_VAR(voice,debugRecordUntil) = diag_tickTime + FIELDLINK_DEBUG_CAPTURE_DURATION;
    FIELDLINK_VAR(voice,debugObject) = "Sign_Sphere25cm_F" createVehicleLocal [0,0,0];
    FIELDLINK_VAR(voice,debugObject) setPosASL _position;
    FIELDLINK_VAR(voice,debugMarker) = createMarkerLocal [FIELDLINK_QVAR(voice,debugMarker), _position];
    FIELDLINK_VAR(voice,debugMarker) setMarkerTypeLocal "mil_dot";
    FIELDLINK_VAR(voice,debugMarker) setMarkerTextLocal "Fieldlink debug speaker";
    hintSilent "Fieldlink debug: speak for five seconds. Your clip will repeat privately from this marker for one minute. Use headphones. No audio file is saved.";
    if (_radioSlot > 0) then {
        FIELDLINK_VAR(voice,debugMarker) setMarkerTextLocal "Fieldlink radio test source";
        hintSilent format ["Fieldlink radio test: hold %1 PTT and speak now for five seconds. Playback keeps this channel and code. Your live voice is suppressed during the test.",["primary","additional"] select (_radioSlot - 1)];
    };
} else {
    hintSilent (if (_result == "OK") then {"Fieldlink debug speaker stopped."} else {format ["Fieldlink debug: %1", _result]});
};
