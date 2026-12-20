#include "\z\fieldlink\addons\main\script_function.hpp"
private _sectionAt=diag_tickTime;
// Keep dead vehicles registered so revival works; remove only deleted references.
fieldlink_speaker_registry = fieldlink_speaker_registry select {!isNull _x};
private _vehicles = fieldlink_speaker_registry select {alive _x && {_x isKindOf "LandVehicle" || {_x isKindOf "Air"} || {_x isKindOf "Ship"}}};
private _speakers = fieldlink_speaker_registry select {_x isKindOf "fieldlink_speaker_charge6"};
if (isServer) then {{if (!alive _x) then {detach _x;deleteVehicle _x;};} forEach _speakers;};
private _objects = (_speakers select {!isNull _x && {alive _x}}) + _vehicles;
["speaker_registry",_sectionAt] call FIELDLINK_FUNC(main,timing);
if (isServer) then {
 _sectionAt=diag_tickTime;
 {if ((_x getVariable ["fieldlink_speaker_id",0]) == 0 && {fieldlink_speaker_nextId < 4096}) then {fieldlink_speaker_nextId=fieldlink_speaker_nextId+1;_x setVariable ["fieldlink_speaker_id",fieldlink_speaker_nextId,true];};} forEach _objects;
 [_objects] call FIELDLINK_FUNC(speaker,seats);
 ["speaker_seats",_sectionAt] call FIELDLINK_FUNC(main,timing);
 _sectionAt=diag_tickTime;
    {
        if (isNull _x) then {continue;};
        if !(_x in _objects) then {
            private _id = _x getVariable ["fieldlink_speaker_id",0];
            if (_id > 0) then {FIELDLINK_EXTENSION callExtension format ["music_grant %1 0 0 0 0 0 0 - 0",_id];};
        };
    } forEach fieldlink_speaker_objects;
    private _audible = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music_activity");
    private _active = 0;
    private _humans = allPlayers select {!(_x isKindOf "HeadlessClient_F")};
    private _skipped=0;
    {
        private _object = _x;
        private _id = _object getVariable ["fieldlink_speaker_id",0];
        if (_id == 0 && {fieldlink_speaker_nextId < 4096}) then {fieldlink_speaker_nextId = fieldlink_speaker_nextId+1;_id = fieldlink_speaker_nextId;_object setVariable ["fieldlink_speaker_id",_id,true];};
        if (_id == 0) then {continue;};
        if !([_object] call FIELDLINK_FUNC(speaker,needsUpdate)) then {_skipped=_skipped+1;continue;};
        if ((_object getVariable ["fieldlink_broadcast_tuned",0]) > 0 && {!isNil "fieldlink_fnc_broadcast_receiver"}) then {
            if ([_object,_object in _vehicles,_active,_audible] call fieldlink_fnc_broadcast_receiver) then {_active=_active+1;};
            continue;
        };
        private _source = _object getVariable ["fieldlink_speaker_source",objNull];
        private _sourceOwner = _object getVariable ["fieldlink_speaker_sourceOwner",-1];
        private _sourceUid = _object getVariable ["fieldlink_speaker_sourceUid",""];
        if (!isNull _source && {!(_source in allPlayers)}) then {
            private _replacement = allPlayers select {owner _x == _sourceOwner && {getPlayerUID _x == _sourceUid}};
            if (_replacement isNotEqualTo []) then {_source = _replacement select 0;_object setVariable ["fieldlink_speaker_source",_source,true];};
        };
        if (isNull _source || {!(_source in allPlayers)}) then {_object setVariable ["fieldlink_speaker_playing",false,true];_object setVariable ["fieldlink_speaker_source",objNull,true];};
        private _builtIn = _object in _vehicles;
        private _outsideEffective = _builtIn && {(_object getVariable ["fieldlink_speaker_outside",false]) || {(([objNull,_object] call FIELDLINK_FUNC(voice,vehicleProfile)) select 1) in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR]}};
        private _policy = [!isNull _source,_object getVariable ["fieldlink_speaker_playing",false],_humans apply {_x distance _object},_active,_object getVariable ["fieldlink_speaker_volume",0.5],_builtIn,_outsideEffective,_object getVariable ["fieldlink_speaker_seatPaused",false]] call FIELDLINK_FUNC(speaker,playbackPolicy);
        _policy params ["_stream","_reason","_audibleRange"];
        if ([_object] call FIELDLINK_FUNC(main,empDisabled)) then {_stream=false;_reason="EMP outage";};
        if ((_object getVariable ["fieldlink_speaker_reason",""]) isNotEqualTo _reason) then {_object setVariable ["fieldlink_speaker_reason",_reason,true];};
        if (_stream) then {_active = _active+1;};
        if ((_object getVariable ["fieldlink_speaker_stream",false]) isNotEqualTo _stream) then {_object setVariable ["fieldlink_speaker_stream",_stream,true];};
        private _peer = if (_stream) then {parseNumber (_source getVariable ["fieldlink_voice_peerId","0"])} else {0};
        private _pos = (getPosASL _object) vectorAdd [0,0,0.1];
        private _outside = _object getVariable ["fieldlink_speaker_outside",false];
        private _parent = attachedTo _object;
        private _vehicleId = "-";
        private _cabin = 0;
        if (_parent isKindOf "CAManBase") then {
            private _profile = [_parent] call FIELDLINK_FUNC(voice,vehicleProfile);
            if (!isNull (_profile select 0) && {!(_profile select 2)}) then {_vehicleId = netId (_profile select 0);_cabin = _profile select 1;};
        };
        if (_builtIn) then {
            _vehicleId = netId _object;
            _cabin = ([objNull,_object] call FIELDLINK_FUNC(voice,vehicleProfile)) select 1;
            if (_cabin in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR]) then {
                if (!_outside) then {_object setVariable ["fieldlink_speaker_outside",true,true];};
                _outside = true;
            };
        };
        private _opening = if (_builtIn && {_stream} && {!_outside}) then {[_object] call FIELDLINK_FUNC(speaker,cabinOpening)} else {0};
        private _volume = _object getVariable ["fieldlink_speaker_volume",0.5];
        FIELDLINK_EXTENSION callExtension format ["music_grant %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12",_id,_peer,_pos select 0,_pos select 1,_pos select 2,_volume,_object getVariable ["fieldlink_speaker_eq",0],_vehicleId,_cabin,[0,1] select _builtIn,[0,1] select _outside,_opening];
        if (_stream && {_id in _audible} && {_volume > 0} && {serverTime >= fieldlink_speaker_aiAt} && {missionNamespace getVariable ["fieldlink_voice_aiHearing",true]}) then {
            {
                if (!isPlayer _x && {alive _x}) then {
                    private _path = [_pos,eyePos _x,_object,_x] call FIELDLINK_FUNC(voice,obstruction);
                    private _cabinLoss = if (_builtIn && {!_outside} && {objectParent _x != _object}) then {(_cabin min 3)*(1-_opening)} else {0};
                    private _range = _audibleRange*((0.3^((_path select 0)+_cabinLoss)) max 0.08);
                    if (_object distance _x < _range) then {[_x,_source,getPosATL _object] remoteExecCall [FIELDLINK_QFUNC(speaker,ai),owner _x];};
                };
            } forEach (_object nearEntities ["CAManBase",_audibleRange]);
        };
    } forEach _objects;
    ["speaker_grants",_sectionAt] call FIELDLINK_FUNC(main,timing);
    if (missionNamespace getVariable ["fieldlink_main_rptDebug",false] && {diag_tickTime >= (missionNamespace getVariable ["fieldlink_speaker_workReportAt",0])}) then {
     fieldlink_speaker_workReportAt=diag_tickTime+10;
     [{format ["Fieldlink speaker work: objects=%1 untouchedSkipped=%2 active=%3",count _objects,_skipped,_active]}] call FIELDLINK_FUNC(main,rptLog);
    };
    if (serverTime >= fieldlink_speaker_aiAt) then {fieldlink_speaker_aiAt = serverTime+3;};
};
fieldlink_speaker_objects = _objects;
if (!hasInterface || {isNull player}) exitWith {};
_sectionAt=diag_tickTime;
if !(player getVariable ["fieldlink_speaker_listeningBound",false]) then {
 player setVariable ["fieldlink_speaker_listeningBound",true];
 player addAction ["Nearby music: personal volume / mute",{["nearby"] call FIELDLINK_FUNC(speaker,ui);},nil,1.4,false,true,"","alive _this && {(fieldlink_speaker_objects findIf {_x distance _this <= 200 && {_x getVariable ['fieldlink_speaker_playing',false]}}) >= 0}"];
};
{[_x] call FIELDLINK_FUNC(speaker,bind);} forEach (_objects - _vehicles);
{
 if !(_x getVariable ["fieldlink_speaker_radioBound",false]) then {
  _x setVariable ["fieldlink_speaker_radioBound",true];
  _x addAction ["Vehicle music radio",{params ["_target"];["open",_target] call FIELDLINK_FUNC(speaker,ui);},nil,1.5,false,true,"","alive _target && {vehicle _this == _target}",50];
 };
} forEach _vehicles;
private _ace = isClass (configFile >> "CfgPatches" >> "ace_interact_menu");
if (_ace) then {call FIELDLINK_FUNC(speaker,ace);};
if (!_ace && {!(player getVariable ["fieldlink_speaker_selfBound",false])}) then {
    player setVariable ["fieldlink_speaker_selfBound",true];
    player addAction ["Control belt BBB speaker",{private _speakers = attachedObjects player select {_x isKindOf "fieldlink_speaker_charge6"};if (_speakers isNotEqualTo []) then {["open",_speakers select 0] call FIELDLINK_FUNC(speaker,ui);};},nil,1.5,false,true,"","(attachedObjects _this findIf {_x isKindOf 'fieldlink_speaker_charge6'}) >= 0"];
};
private _inventory = (items player) select {getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_speaker_class") != ""};
_inventory = _inventory arrayIntersect _inventory;
if (_ace) then {_inventory = [];};
private _signature = [player,_inventory];
if (_signature isNotEqualTo (missionNamespace getVariable ["fieldlink_speaker_inventorySignature",[]])) then {
 {(_x select 0) removeAction (_x select 1);} forEach (missionNamespace getVariable ["fieldlink_speaker_inventoryActions",[]]);
 private _actions = [];
 {
  private _class = _x;
  private _label = getText (configFile >> "CfgWeapons" >> _class >> "displayName");
  {
   _x params ["_verb","_text"];
   private _id = player addAction [_text+_label,{params ["_target","_caller","_id","_args"];_args params ["_verb","_class"];[_caller,objNull,_verb,_class] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];},[_verb,_class],1.4,false,true,"","alive _this && {isNull objectParent _this}"];
   _actions pushBack [player,_id];
  } forEach [["deployGround","Place on ground: "],["deployBelt","Attach to rear belt: "]];
 } forEach _inventory;
 fieldlink_speaker_inventoryActions = _actions;
 fieldlink_speaker_inventorySignature = _signature;
};
["speaker_interactions",_sectionAt] call FIELDLINK_FUNC(main,timing);
_sectionAt=diag_tickTime;
call FIELDLINK_FUNC(speaker,occlusion);
["speaker_occlusion",_sectionAt] call FIELDLINK_FUNC(main,timing);
_sectionAt=diag_tickTime;
private _folder = missionNamespace getVariable ["fieldlink_speaker_folder",""];
if (_folder isNotEqualTo fieldlink_speaker_lastFolder) then {
    {if ((_x getVariable ["fieldlink_speaker_source",objNull]) == player) then {[player,_x,"sourceStop"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];};} forEach _objects;
    FIELDLINK_EXTENSION callExtension "music stop";
    FIELDLINK_EXTENSION callExtension ("music folder "+_folder);fieldlink_speaker_lastFolder = _folder;fieldlink_speaker_localSelection = [];};
private _handoff = player getVariable ["fieldlink_speaker_handoff",[]];
if (_handoff isNotEqualTo [] && {_handoff isNotEqualTo (missionNamespace getVariable ["fieldlink_speaker_lastHandoff",[]])}) then {
 _handoff params ["_from","_to"];
 if (count fieldlink_speaker_localSelection == 3) then {
  if ((fieldlink_speaker_localSelection select 0) == _from) then {if ((FIELDLINK_EXTENSION callExtension format ["music retarget %1 %2",_from,_to]) == "OK") then {fieldlink_speaker_localSelection set [0,_to];private _lastSeek=missionNamespace getVariable ["fieldlink_speaker_lastSeek",[]];if (_lastSeek isNotEqualTo []) then {_lastSeek set [0,_to];fieldlink_speaker_lastSeek=_lastSeek;};};};
 };
 fieldlink_speaker_lastHandoff = +_handoff;
};
private _owned = _objects select {(_x getVariable ["fieldlink_speaker_source",objNull]) == player};
if (_owned isEqualTo []) then {
    if (fieldlink_speaker_localSelection isNotEqualTo []) then {FIELDLINK_EXTENSION callExtension "music stop";fieldlink_speaker_localSelection = [];};
} else {
    private _object = _owned select 0;
    private _track = _object getVariable ["fieldlink_speaker_track",0];
    private _indices = _object getVariable ["fieldlink_speaker_indices",[]];
    private _fileIndex = _indices param [_track,_track];
    private _selection = [_object getVariable ["fieldlink_speaker_id",0],_fileIndex,_object getVariable ["fieldlink_speaker_epoch",0]];
    private _nativeBefore = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music status");
    if (count _nativeBefore == 3 && {(_nativeBefore select 0) isNotEqualTo (_selection select 0)}) then {fieldlink_speaker_localSelection = [];};
    if (_selection isNotEqualTo fieldlink_speaker_localSelection) then {
        private _result = FIELDLINK_EXTENSION callExtension format ["music select %1 %2 %3",_selection select 0,_selection select 1,_selection select 2];
        if (_result == "OK") then {fieldlink_speaker_localSelection = _selection;} else {hintSilent _result;};
    };
    FIELDLINK_EXTENSION callExtension format ["music gate %1",[0,1] select (_object getVariable ["fieldlink_speaker_stream",false])];
    private _timing = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music timing");
    private _seekKey = [_selection select 0,_selection select 2,_object getVariable ["fieldlink_speaker_seekSerial",0]];
    if (count _timing == 5 && {(_timing select 4)>0} && {_seekKey isNotEqualTo (missionNamespace getVariable ["fieldlink_speaker_lastSeek",[]])}) then {
     if ((_seekKey select 2)>0) then {FIELDLINK_EXTENSION callExtension format ["music seek %1",(_object getVariable ["fieldlink_speaker_seek",0]) min (_timing select 4)];};
     fieldlink_speaker_lastSeek = _seekKey;
    };
    if (count _timing == 5 && {diag_tickTime >= (missionNamespace getVariable ["fieldlink_speaker_nextTiming",0])}) then {
     [player,_object,"telemetry",[_selection select 2,_timing select 3,_timing select 4]] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];fieldlink_speaker_nextTiming=diag_tickTime+1;
    };
    private _status = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music status");
    if (count _status == 3 && {(_status select 2) isNotEqualTo ""}) then {
        hintSilent ("BBB: "+(_status select 2));
        [player,_object,"sourceStop"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];
    };
    if (count _status == 3 && {_status select 1} && {fieldlink_speaker_finishEpoch isNotEqualTo _selection} && {(_status select 2) == ""}) then {
        fieldlink_speaker_finishEpoch = +_selection;
        [player,_object,"ended",_selection select 2] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];
    };
};
["speaker_local_playback",_sectionAt] call FIELDLINK_FUNC(main,timing);
_sectionAt=diag_tickTime;
if (!isNull (findDisplay 7860)) then {["refresh"] call FIELDLINK_FUNC(speaker,ui);};

["speaker_panel",_sectionAt] call FIELDLINK_FUNC(main,timing);
