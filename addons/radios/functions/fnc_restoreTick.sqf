#include "\z\fieldlink\addons\main\script_function.hpp"
if (FIELDLINK_VAR(radios,pendingRestore) isEqualTo []) exitWith {};
FIELDLINK_VAR(radios,pendingRestore) params ["_unit","_entries","_deadline"];
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {};
if (_unit isNotEqualTo player || {!alive _unit} || {diag_tickTime > _deadline}) exitWith {
    FIELDLINK_VAR(radios,pendingRestore) = [];
    systemChat "Fieldlink: radio settings restore ended before radio assignment completed.";
};
private _locations = [_unit] call FIELDLINK_FUNC(radios,locations);
if ((_locations findIf {[_x select 2] call FIELDLINK_FUNC(radios,isPrototype) || {isNil {FIELDLINK_VAR(radios,clientStates) get (_x select 2)}}}) >= 0) exitWith {};
FIELDLINK_VAR(radios,pendingRestore) = [];
private _selected = FIELDLINK_VAR(radios,selected);
private _restored = 0;
{
    _x params ["_location","_index","_state","_active"];
    private _match = _locations findIf {(_x select 0) == _location && {(_x select 1) == _index}};
    if (_match >= 0) then {
        private _class = (_locations select _match) select 2;
        private _kind = ["SR","LR"] select (([_class] call FIELDLINK_FUNC(radios,maxChannel)) == FIELDLINK_LR_MAX_CHANNEL);
        missionNamespace setVariable ["fieldlink_channelPending_"+_kind,diag_tickTime+5];
        ["save",_class,[_class,_state] call FIELDLINK_FUNC(radios,defaults)] call FIELDLINK_FUNC(radios,request);
        if (_active) then {_selected = _class;missionNamespace setVariable [[FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select (([_class] call FIELDLINK_FUNC(radios,maxChannel)) == FIELDLINK_LR_MAX_CHANNEL),_class];};
        _restored = _restored + 1;
    };
} forEach _entries;
FIELDLINK_VAR(radios,selected) = _selected;
["sync",_selected] call FIELDLINK_FUNC(radios,request);
systemChat format ["Fieldlink: requested settings restore for %1 carried radio(s).",_restored];
