#include "..\script_component.hpp"
if (isServer) then {
    FIELDLINK_VAR(radios,boosters) = [];
    publicVariable FIELDLINK_QVAR(radios,boosters);
    [{
        private _valid = FIELDLINK_VAR(radios,boosters) select {!isNull _x && {alive _x}};
        if (count _valid != count FIELDLINK_VAR(radios,boosters)) then {FIELDLINK_VAR(radios,boosters) = _valid;publicVariable FIELDLINK_QVAR(radios,boosters);};
    },1] call CBA_fnc_addPerFrameHandler;
    FIELDLINK_VAR(radios,towerObjects) = createHashMap;
    FIELDLINK_VAR(radios,towerMarkers) = createHashMap;
    FIELDLINK_VAR(radios,nextTowerId) = FIELDLINK_TOWER_ID_BASE;
    FIELDLINK_VAR(radios,nextTowerScan) = 0;
    FIELDLINK_VAR(radios,towerScanRunning) = false;
    [FIELDLINK_FUNC(radios,towerTick),1] call CBA_fnc_addPerFrameHandler;
    FIELDLINK_VAR(radios,vehicleReceivers) = createHashMap;
    FIELDLINK_VAR(radios,nextVehicleReceiver) = FIELDLINK_VEHICLE_PEER_BASE;
    [FIELDLINK_FUNC(radios,vehicleTick),0.25] call CBA_fnc_addPerFrameHandler;
    FIELDLINK_VAR(radios,forestCache) = createHashMap;
    [FIELDLINK_FUNC(radios,propagation),0.1] call CBA_fnc_addPerFrameHandler;
    FIELDLINK_VAR(radios,states) = createHashMap;
    [{
        {
            private _unit = _x;
            private _inventory = [_unit] call FIELDLINK_FUNC(radios,inventory);
            {
                private _base = _x;
                private _key = [FIELDLINK_QVAR(radios,shortActive),FIELDLINK_QVAR(radios,longActive)] select _forEachIndex;
                private _class = _unit getVariable [_key,""];
                private _available = _inventory select {!(_x in FIELDLINK_RADIO_BASES) && {([_x] call FIELDLINK_FUNC(radios,base)) == _base}};
                if (!(_class in _available)) then {_class = _available param [0,""];_unit setVariable [_key,_class];};
                private _owned = _class != "";
                private _s = FIELDLINK_VAR(radios,states) getOrDefault [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];
                _s params ["_p","_a","_lp","_cp","_la","_ca","_v","_ep","_ea","_speaker"];
                if (_forEachIndex == 1) then {
                    private _mounted = (_class find FIELDLINK_VEHICLE_RADIO_PREFIX) == 0;
                    private _stationPeer = "0";
                    if (_mounted) then {
                        private _station = [_unit] call FIELDLINK_FUNC(radios,vehicleStation);
                        if (_station isNotEqualTo []) then {_stationPeer = (((_station select 0) getVariable [FIELDLINK_QVAR(radios,stations),createHashMap]) getOrDefault [_station select 1,"0"]);};
                    };
                    FIELDLINK_EXTENSION callExtension format ["mounted_speaker %1 %2 %3",owner _unit,parseNumber (_speaker && {_mounted}),_stationPeer];
                };
                private _range = [_unit,_class] call FIELDLINK_FUNC(radios,range);
                FIELDLINK_EXTENSION callExtension format ["radio_peer2 %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12 %13",owner _unit,_forEachIndex,_ep,_ea,[0,1] select _speaker,_p,[-1,parseNumber _cp] select _lp,_a,[-1,parseNumber _ca] select _la,_v/10,[0,1] select _owned,_range,[_class] call FIELDLINK_FUNC(radios,maxChannel)];
            } forEach FIELDLINK_RADIO_BASES;
        } forEach allPlayers;
        private _heard = FIELDLINK_EXTENSION callExtension "radio_speakers";
        if ((_heard select [0,1]) == "[") then {
            {
                _x params ["_owner","_volume"];
                private _unit = objNull;{if (owner _x == _owner) exitWith {_unit = _x;};} forEach allPlayers;
                private _vehicleSpeaker = isNull _unit;
                if (_vehicleSpeaker) then {_unit = (FIELDLINK_VAR(radios,vehicleReceivers) getOrDefault [_owner toFixed 0,[objNull,""]]) select 0;};
                if (!isNull _unit && {serverTime - (_unit getVariable [FIELDLINK_QVAR(radios,lastSpeakerHearing),-100]) >= 1}) then {
                    _unit setVariable [FIELDLINK_QVAR(radios,lastSpeakerHearing),serverTime];
                    [_unit,FIELDLINK_RADIO_SPEAKER_RANGE,_volume,_vehicleSpeaker] call FIELDLINK_FUNC(voice,hearAt);
                };
            } forEach parseSimpleArray _heard;
        };
    },0.25] call CBA_fnc_addPerFrameHandler;
};
if (!hasInterface) exitWith {};
[FIELDLINK_FUNC(radios,boosterActions),0.5] call CBA_fnc_addPerFrameHandler;
FIELDLINK_VAR(radios,clientStates) = createHashMap;
FIELDLINK_VAR(radios,selected) = "";
FIELDLINK_VAR(radios,shortSelected) = "";
FIELDLINK_VAR(radios,longSelected) = "";
FIELDLINK_VAR(radios,longPrimaryPTT) = false;
FIELDLINK_VAR(radios,longAdditionalPTT) = false;
FIELDLINK_VAR(radios,primaryPTT) = false;
FIELDLINK_VAR(radios,additionalPTT) = false;
FIELDLINK_VAR(radios,nextSync) = 0;
FIELDLINK_VAR(radios,debugSlot) = 1;
FIELDLINK_VAR(radios,pendingRestore) = [];
[{!isNull player && {isPlayer player}}, {
    [FIELDLINK_FUNC(radios,spawn),[player],1] call CBA_fnc_waitAndExecute;
}] call CBA_fnc_waitUntilAndExecute;
addMissionEventHandler ["EntityRespawned", {
    params ["_unit"];
    if (local _unit && {isPlayer _unit}) then {
        _unit setVariable [FIELDLINK_QVAR(radios,spawnDone),false];
        [FIELDLINK_FUNC(radios,spawn),[_unit],1] call CBA_fnc_waitAndExecute;
    };
}];
[FIELDLINK_RADIO_CATEGORY,"debugRadio","Start/stop private radio test (last PRI/ADD selection)",{call FIELDLINK_FUNC(radios,debugToggle)},{false},[FIELDLINK_KEY_F10,[true,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"primaryPTT","Transmit on short-range primary",{FIELDLINK_VAR(radios,primaryPTT) = true; true},{FIELDLINK_VAR(radios,primaryPTT) = false; true},[FIELDLINK_KEY_CAPS,[false,false,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"additionalPTT","Transmit on short-range additional",{FIELDLINK_VAR(radios,additionalPTT) = true; true},{FIELDLINK_VAR(radios,additionalPTT) = false; true},[FIELDLINK_KEY_CAPS,[false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_FUNC(radios,tick),0.1] call CBA_fnc_addPerFrameHandler;
[FIELDLINK_FUNC(radios,uiTick),0.1] call CBA_fnc_addPerFrameHandler;
[FIELDLINK_RADIO_CATEGORY,"codeShortPrimary","Toggle code: short-range primary",{[FIELDLINK_RADIO_BASE,0] call FIELDLINK_FUNC(radios,toggleCode)},{false},[FIELDLINK_KEY_NUMPAD1,[false,true,false]],false] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"codeShortAdditional","Toggle code: short-range additional",{[FIELDLINK_RADIO_BASE,1] call FIELDLINK_FUNC(radios,toggleCode)},{false},[FIELDLINK_KEY_NUMPAD2,[false,true,false]],false] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"codeLongPrimary","Toggle code: long-range primary",{[FIELDLINK_LR_BASE,0] call FIELDLINK_FUNC(radios,toggleCode)},{false},[FIELDLINK_KEY_NUMPAD3,[false,true,false]],false] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"codeLongAdditional","Toggle code: long-range additional",{[FIELDLINK_LR_BASE,1] call FIELDLINK_FUNC(radios,toggleCode)},{false},[FIELDLINK_KEY_NUMPAD4,[false,true,false]],false] call CBA_fnc_addKeybind;

[FIELDLINK_RADIO_CATEGORY,"longPrimaryPTT","Transmit on long-range primary",{FIELDLINK_VAR(radios,longPrimaryPTT) = true;true},{FIELDLINK_VAR(radios,longPrimaryPTT) = false;true},[FIELDLINK_KEY_CAPS,[false,false,true]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"longAdditionalPTT","Transmit on long-range additional",{FIELDLINK_VAR(radios,longAdditionalPTT) = true;true},{FIELDLINK_VAR(radios,longAdditionalPTT) = false;true},[FIELDLINK_KEY_CAPS,[false,true,true]]] call CBA_fnc_addKeybind;

// Only consume these keys while a local placement session is active.
[FIELDLINK_RADIO_CATEGORY,"boosterConfirm","Confirm booster placement",{["confirm"] call FIELDLINK_FUNC(radios,boosterPlacement)},{false},[FIELDLINK_KEY_ENTER,[false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"boosterCancel","Cancel booster placement",{["cancel"] call FIELDLINK_FUNC(radios,boosterPlacement)},{false},[FIELDLINK_KEY_BACKSPACE,[false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"boosterLeft","Rotate booster left",{["left"] call FIELDLINK_FUNC(radios,boosterPlacement)},{false},[FIELDLINK_KEY_LEFT,[false,true,false]]] call CBA_fnc_addKeybind;
[FIELDLINK_RADIO_CATEGORY,"boosterRight","Rotate booster right",{["right"] call FIELDLINK_FUNC(radios,boosterPlacement)},{false},[FIELDLINK_KEY_RIGHT,[false,true,false]]] call CBA_fnc_addKeybind;
