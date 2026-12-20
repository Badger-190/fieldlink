#include "\z\fieldlink\addons\main\script_function.hpp"
private _scan = [];
{
    private _kind = _x;private _band = _forEachIndex;
    ["capture",_kind] call FIELDLINK_FUNC(radios,channels);
    if (alive player) then {_scan append (["scanRows",_kind] call FIELDLINK_FUNC(radios,channels));};
    for "_slot" from 0 to 1 do {
        FIELDLINK_EXTENSION callExtension format ["radio_mix %1 %2 %3",_band*2+_slot,(call FIELDLINK_FUNC(main,storageNamespace)) getVariable [format ["fieldlink_channelGain_%1_%2",_kind,_slot],1],missionNamespace getVariable ["fieldlink_radios_prioritySlot",-1]];
    };
} forEach ["SR","LR"];
fieldlink_radios_scanning = _scan isNotEqualTo [];
private _handset = player getVariable ["fieldlink_handset",[]];
if (_handset isNotEqualTo []) then {_scan = _handset select 4;};
private _args = _scan apply {format ["%1 %2 %3",_x select 0,_x select 1,_x select 2]};
FIELDLINK_EXTENSION callExtension format ["radio_scan %1 %2",count _scan,_args joinString " "];
["scan","",_scan] call FIELDLINK_FUNC(radios,request);
