#include "..\script_component.hpp"
fieldlink_speaker_nextId = 0;
fieldlink_speaker_objects = [];
fieldlink_speaker_paths = createHashMap;
fieldlink_speaker_localSelection = [];
fieldlink_speaker_lastFolder = "__unset__";
fieldlink_speaker_finishEpoch = -1;
fieldlink_speaker_aiAt = 0;
[{call FIELDLINK_FUNC(speaker,tick);},0.25,[]] call CBA_fnc_addPerFrameHandler;

if (isServer) then {
    // Revoke before deleting: packing and destruction must not leave a relay emitter alive.
    addMissionEventHandler ["EntityDeleted",{
        params ["_object"];
        private _id = _object getVariable ["fieldlink_speaker_id",0];
        if (_id > 0) then {FIELDLINK_EXTENSION callExtension format ["music_grant %1 0 0 0 0 0 0 - 0",_id];};
    }];
    addMissionEventHandler ["EntityKilled",{
        params ["_object"];
        if (_object isKindOf "fieldlink_speaker_charge6") then {
            private _id = _object getVariable ["fieldlink_speaker_id",0];
            if (_id > 0) then {FIELDLINK_EXTENSION callExtension format ["music_grant %1 0 0 0 0 0 0 - 0",_id];};
            detach _object;deleteVehicle _object;
        };
    }];
    addMissionEventHandler ["HandleDisconnect",{
        params ["_unit"];
        {
            if ((_x getVariable ["fieldlink_speaker_source",objNull]) == _unit) then {
                _x setVariable ["fieldlink_speaker_playing",false,true];
                _x setVariable ["fieldlink_speaker_stream",false,true];
                _x setVariable ["fieldlink_speaker_source",objNull,true];
                _x setVariable ["fieldlink_speaker_reason","Off",true];
                private _speakerId = _x getVariable ["fieldlink_speaker_id",0];
                if (_speakerId > 0) then {FIELDLINK_EXTENSION callExtension format ["music_grant %1 0 0 0 0 0 0 - 0",_speakerId];};
            };
        } forEach fieldlink_speaker_objects;
        false
    }];
};
