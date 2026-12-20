#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_class","",[""]],["_data",[],[[]]]];
if (!isServer || {isNull _unit} || {!isPlayer _unit}) exitWith {};
private _host = !isRemoteExecuted && {hasInterface} && {_unit isEqualTo player} && {local _unit};
if (!_host && {!isRemoteExecuted || {remoteExecutedOwner != owner _unit}}) exitWith {};
if (_action in ["allocateAck","allocateRetired"]) exitWith {
 private _pending = _unit getVariable ["fieldlink_radios_pendingAssignments",createHashMap];
 private _base = [_class] call FIELDLINK_FUNC(radios,family);
 if (_base != "" && {(_pending getOrDefault [_base,""]) == _class}) then {
  if (_action == "allocateRetired") exitWith {
   private _owned=[_unit] call FIELDLINK_FUNC(radios,inventory);
   if (_base in _owned && {!(_class in _owned)}) then {
    _pending deleteAt _base;
    _unit setVariable ["fieldlink_radios_pendingAssignments",_pending];
    // Its state remains reserved: delayed replies and dropped copies stay unique.
    [{format ["Fieldlink radio retired stale reservation: unit=%1 identity=%2 family=%3",netId _unit,_class,_base]}] call FIELDLINK_FUNC(main,rptLog);
   };
  };
  // Keep retrying this reservation until server inventory/world observation confirms it.
  // An ACK can arrive before Arma replicates the replacement inventory.
  if ((_unit getVariable ["fieldlink_radios_lastAssignmentAck",""]) != _class) then {
   _unit setVariable ["fieldlink_radios_lastAssignmentAck",_class];
   [{format ["Fieldlink radio assignment acknowledged: unit=%1 identity=%2 awaiting server observation",netId _unit,_class]}] call FIELDLINK_FUNC(main,rptLog);
  };
 };
};
if (_action in ["worldEdit","worldSave"]) exitWith {[_unit,_action,_class,_data] call FIELDLINK_FUNC(radios,worldConfigure);};
if (_action in ["presetEdit","presetPut","presetDelete"]) exitWith {[_unit,_action,_class,_data] call FIELDLINK_FUNC(radios,presetServer);};
if (_action == "scan") exitWith {[_unit,_data] call FIELDLINK_FUNC(radios,scanServer);};
private _controls = ([_unit,_unit getVariable [FIELDLINK_QVAR(voice,serverLevel),FIELDLINK_VOICE_DEFAULT_LEVEL]] call FIELDLINK_FUNC(voice,communication)) select 3;
if (!_controls && {_action != "sync" || {!(_class in [_unit getVariable [FIELDLINK_QVAR(radios,shortActive),""],_unit getVariable [FIELDLINK_QVAR(radios,longActive),""]])}}) exitWith {};
if (_action != "sync" && {_action != "allocate"} && {[_unit,_class] call FIELDLINK_FUNC(main,empDisabled)}) exitWith {};
private _maximum = [_class] call FIELDLINK_FUNC(radios,maxChannel);
private _minimum = [FIELDLINK_SR_MIN_CHANNEL,FIELDLINK_RADIO_MIN_CHANNEL] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
private _inventory = [_unit] call FIELDLINK_FUNC(radios,inventory);
private _result = [];
private _assigned = "";
private _base = "";
private _notice = "";
if (_action == "allocate") then {
    private _allocation = [_unit,_inventory] call FIELDLINK_FUNC(radios,allocate);
    _assigned = _allocation select 0;_base = _allocation select 1;_notice = _allocation select 2;
    _inventory = [_unit] call FIELDLINK_FUNC(radios,inventory);
} else {
    if (_class in _inventory && {!([_class] call FIELDLINK_FUNC(radios,isPrototype))}) then {
        if (!(_class in FIELDLINK_VAR(radios,states))) then {FIELDLINK_VAR(radios,states) set [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];};
        if (_action != "toggleCode") then {
            private _key = [FIELDLINK_QVAR(radios,shortActive),FIELDLINK_QVAR(radios,longActive)] select (_maximum == FIELDLINK_LR_MAX_CHANNEL);
            _unit setVariable [_key,_class];
        };
        if (_action == "toggleCode" && {count _data == 1} && {(_data select 0) in [0,1]}) then {
            private _state = +(FIELDLINK_VAR(radios,states) get _class);
            private _index = [2,4] select (_data select 0);
            _state set [_index,!(_state select _index)];
            FIELDLINK_VAR(radios,states) set [_class,_state];
            _notice = format ["Fieldlink: %1, %2 code %3.",([_class] call FIELDLINK_FUNC(radios,name)),["primary","additional"] select (_data select 0),["OFF","ON"] select (_state select _index)];
        };
        if (_action == "preset" && {count _data == 3}) then {
            _data params ["_id","_slot","_revision"];
            private _visible = [_unit] call FIELDLINK_FUNC(radios,presetList);
            if (_id isEqualType "" && {_slot in [0,1]} && {_revision isEqualTo (missionNamespace getVariable ["fieldlink_radios_presetRevision",0])} && {_visible findIf {(_x select 0) == _id} >= 0}) then {
                private _r = fieldlink_radios_presets getOrDefault [_id,[]];
                if (_r isEqualTo []) then {private _assigned = (_unit getVariable ["fieldlink_radios_missionPresets",[]]) select {(_x select 0) == _id};if (_assigned isNotEqualTo []) then {_r = _assigned select 0 select 1;};};
                private _s = [FIELDLINK_VAR(radios,states) get _class,_r,_slot,_minimum,_maximum] call FIELDLINK_FUNC(radios,presetState);
                if (_s isNotEqualTo []) then {
                    FIELDLINK_VAR(radios,states) set [_class,_s];
                    _notice = format ["Fieldlink: %1 loaded to %2.",_r select 0,["primary","additional"] select _slot];
                } else {_notice = "Fieldlink: this preset is outside the selected radio's band.";};
            } else {_notice = "Fieldlink: preset changed or is unavailable. Choose it again from the refreshed list.";};
        };
        if (_action in ["save","channel"] && {count _data == 10}) then {
            _data params ["_primary","_additional","_lockedP","_codeP","_lockedA","_codeA","_volume","_earP","_earA","_speaker"];
            private _validCode = {params ["_code"]; _code isEqualType "" && {count _code == 4} && {((toArray _code) findIf {_x < 48 || {_x > 57}}) < 0}};
            if (_earP in [0,1,2] && {_earA in [0,1,2]} && {_speaker isEqualType true} && {_primary isEqualType 0} && {_additional isEqualType 0} && {_primary >= _minimum && {_primary <= _maximum} && {_primary == floor _primary}} && {_additional >= _minimum && {_additional <= _maximum} && {_additional == floor _additional}} && {_lockedP isEqualType true} && {_lockedA isEqualType true} && {[_codeP] call _validCode} && {[_codeA] call _validCode} && {_volume isEqualType 0} && {_volume >= 0 && {_volume <= 10} && {_volume == floor _volume}}) then {
                FIELDLINK_VAR(radios,states) set [_class,+_data];
            };
        };
    };
};
{
    if (!([_x] call FIELDLINK_FUNC(radios,isPrototype))) then {
        if (!(_x in FIELDLINK_VAR(radios,states))) then {FIELDLINK_VAR(radios,states) set [_x,[_x] call FIELDLINK_FUNC(radios,defaults)];};
        _result pushBackUnique [_x,FIELDLINK_VAR(radios,states) get _x];
    };
} forEach _inventory;
private _reply = [_assigned,_result,_base,_notice,[missionNamespace getVariable ["fieldlink_radios_presetRevision",0],[_unit] call FIELDLINK_FUNC(radios,presetList)],["",_class] select (_action in ["preset","channel"]),_unit];
if (_assigned != "" && {serverTime-(_unit getVariable ["fieldlink_radios_deliveryLogAt",-30])>=10}) then {
 _unit setVariable ["fieldlink_radios_deliveryLogAt",serverTime];
 [{format ["Fieldlink radio assignment delivery: unit=%1 identity=%2 base=%3 host=%4",netId _unit,_assigned,_base,_host]}] call FIELDLINK_FUNC(main,rptLog);
};
if (_host) then {_reply call FIELDLINK_FUNC(radios,response);} else {_reply remoteExecCall [FIELDLINK_QFUNC(radios,response),_unit];};
