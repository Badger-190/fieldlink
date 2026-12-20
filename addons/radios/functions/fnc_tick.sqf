#include "\z\fieldlink\addons\main\script_function.hpp"
if (isNull player) exitWith {};
FIELDLINK_EXTENSION callExtension format ["radio_hiss %1",missionNamespace getVariable [FIELDLINK_QVAR(radios,backgroundHiss),0.2]];
private _background = missionNamespace getVariable [FIELDLINK_QVAR(radios,gameBackground),true];
private _backgroundOpen = _background && {alive player} && {!visibleMap} && {!dialog} && {isNull curatorCamera} && {isNull (findDisplay 49)} && {isNull (findDisplay 602)} && {isNull (uiNamespace getVariable ["RscDisplayArsenal",displayNull])} && {(missionNamespace getVariable ["ace_interact_menu_openedMenuType",-1]) < 0} && {!(missionNamespace getVariable [FIELDLINK_QVAR(radios,missionMusic),false])};
FIELDLINK_EXTENSION callExtension format ["game_background %1 %2",[0,1] select _backgroundOpen,missionNamespace getVariable [FIELDLINK_QVAR(radios,gameBackgroundLevel),0.25]];
call FIELDLINK_FUNC(radios,restoreTick);
private _pttBlocked = call FIELDLINK_FUNC(radios,pttBlocked);
private _voiceEffects = missionNamespace getVariable [FIELDLINK_QVAR(radios,voiceEffects),true];
if (!(_voiceEffects isEqualType true)) then {_voiceEffects = true;};
private _policy = [player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication);
private _inventory = [player] call FIELDLINK_FUNC(radios,inventory);
private _radios = _inventory select {!([_x] call FIELDLINK_FUNC(radios,isPrototype))};
private _handsetKey = (player getVariable ["fieldlink_handset",[]]) param [0,""];
if (_handsetKey != (missionNamespace getVariable ["fieldlink_lastHandset",""])) then {
 missionNamespace setVariable ["fieldlink_lastHandset",_handsetKey];
 {missionNamespace setVariable [_x,false];} forEach ["fieldlink_radios_primaryPTT","fieldlink_radios_additionalPTT","fieldlink_radios_longPrimaryPTT","fieldlink_radios_longAdditionalPTT"];
};
private _panel = findDisplay FIELDLINK_RADIO_IDD;
if (!isNull _panel && {!(FIELDLINK_VAR(radios,selected) in _radios)}) then {closeDialog 0;};

{
    private _base = _x;
    private _index = _forEachIndex;
    private _key = [FIELDLINK_QVAR(radios,shortSelected),FIELDLINK_QVAR(radios,longSelected)] select _index;
    private _available = _radios select {([_x] call FIELDLINK_FUNC(radios,base)) == _base};
    private _class = missionNamespace getVariable [_key,""];
    if (!(_class in _available)) then {_class = _available param [0,""];missionNamespace setVariable [_key,_class];};
    if (diag_tickTime >= FIELDLINK_VAR(radios,nextSync)) then {["sync",_class] call FIELDLINK_FUNC(radios,request);};
    private _s = FIELDLINK_VAR(radios,clientStates) getOrDefault [_class,[]];
    private _active = count _s == 10 && {alive player} && {_class in _available};
    private _handset = player getVariable ["fieldlink_handset",[]];
    if (_handset isNotEqualTo []) then {_active = _index == (_handset select 6) && {alive player};_class = _handset select 2;_s = +(_handset select 3);_s set [9,false];};
    private _empOwner = if (_handset isNotEqualTo []) then {_handset select 1} else {player};
    if ([_empOwner,_class] call FIELDLINK_FUNC(main,empDisabled)) then {_active = false;};
    private _primaryKey = [FIELDLINK_QVAR(radios,primaryPTT),FIELDLINK_QVAR(radios,longPrimaryPTT)] select _index;
    private _additionalKey = [FIELDLINK_QVAR(radios,additionalPTT),FIELDLINK_QVAR(radios,longAdditionalPTT)] select _index;
    if (!_active || {!(_policy select 2)} || {_pttBlocked}) then {missionNamespace setVariable [_primaryKey,false];missionNamespace setVariable [_additionalKey,false];};
    if (!_active) then {_s = [_base] call FIELDLINK_FUNC(radios,defaults);};
    _s params ["_p","_a","_lp","_cp","_la","_ca","_v","_ep","_ea","_speaker"];
    private _transmit = if (missionNamespace getVariable [_additionalKey,false]) then {2} else {[0,1] select (missionNamespace getVariable [_primaryKey,false])};
    private _bridgeResult = FIELDLINK_EXTENSION callExtension format ["radio2 %1 %2 %3 %4 %5 %6 %7 %8 %9 %10 %11 %12",_index,_ep,_ea,[0,1] select _speaker,_p,[-1,parseNumber _cp] select _lp,_a,[-1,parseNumber _ca] select _la,_v/10,[0,1] select _active,_transmit,[0,1] select _voiceEffects];
    if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) then {
    private _diagnostic = [_class,_active,_transmit,_policy select 2,_pttBlocked,_bridgeResult];
    private _diagnosticKey = format ["fieldlink_radioBridge_%1",_index];
    if (_diagnostic isNotEqualTo (missionNamespace getVariable [_diagnosticKey,[]])) then {
        missionNamespace setVariable [_diagnosticKey,_diagnostic];
        [{format ["Fieldlink radio bridge: index=%1 class/active/PTT/allowed/arsenal-or-unfocused/result=%2",_index,_diagnostic]}] call FIELDLINK_FUNC(main,rptLog);
    };
    };
} forEach FIELDLINK_RADIO_BASES;
if (diag_tickTime >= FIELDLINK_VAR(radios,nextSync)) then {
    FIELDLINK_VAR(radios,nextSync) = diag_tickTime + 0.5;
    if (!(call FIELDLINK_FUNC(radios,arsenalActive)) && {(_inventory findIf {[_x] call FIELDLINK_FUNC(radios,isPrototype)}) >= 0}) then {["allocate"] call FIELDLINK_FUNC(radios,request);};
};
if (!(_policy select 3) && {!isNull _panel}) then {closeDialog 0;};
