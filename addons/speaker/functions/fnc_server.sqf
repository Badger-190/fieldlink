#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_object",objNull,[objNull]],["_action","",[""]],["_value",0],["_names",[],[[]]],["_indices",[],[[]]],["_playlist","",[""]]];
if (!isServer || {!isRemoteExecuted} || {isNull _unit} || {remoteExecutedOwner isNotEqualTo owner _unit} || {!isPlayer _unit}) exitWith {};
// Inventory deployment is serialized here, before requiring an existing emitter.
if (_action in ["deployGround","deployBelt"]) exitWith {
 if (!alive _unit || {_unit getVariable ["ACE_isUnconscious",false]} || {!isNull objectParent _unit} || {!(_value isEqualType "")} || {!(_value in items _unit)}) exitWith {};
 private _class = getText (configFile >> "CfgWeapons" >> _value >> "fieldlink_speaker_class");
 if (_class == "" || {!(_class isKindOf "fieldlink_speaker_charge6")}) exitWith {};
 if (_action == "deployBelt" && {(attachedObjects _unit findIf {_x isKindOf "fieldlink_speaker_charge6"}) >= 0}) exitWith {};
 private _before = {_x == _value} count items _unit;
 _unit removeItem _value;
 if (({_x == _value} count items _unit) >= _before) exitWith {};
 private _speaker = createVehicle [_class,_unit modelToWorld [0,1,0],[],0,"CAN_COLLIDE"];
 if (isNull _speaker) exitWith {_unit addItem _value;};
 _speaker setVariable ["fieldlink_speaker_itemClass",_value,true];
 if (!isNil "fieldlink_fnc_emp_convert") then {[_unit,_value,_speaker,"*"] call fieldlink_fnc_emp_convert;};
 if (_action == "deployBelt") then {_speaker attachTo [_unit,[0,-0.23,0.02],"Pelvis",true];_speaker setDir 180;} else {_speaker setVectorUp surfaceNormal getPosATL _speaker;};
};
if (isNull _object || {!alive _object}) exitWith {};
private _vehicleRadio = _object isKindOf "LandVehicle" || {_object isKindOf "Air"} || {_object isKindOf "Ship"};
if (!(_object isKindOf "fieldlink_speaker_charge6") && {!_vehicleRadio}) exitWith {};
if (_vehicleRadio && {_action in ["belt","ground","pack"]}) exitWith {};
private _source = _object getVariable ["fieldlink_speaker_source",objNull];
private _epoch = _object getVariable ["fieldlink_speaker_epoch",0];
if (_action == "sourceStop") exitWith {if (_unit == _source) then {_object setVariable ["fieldlink_speaker_playing",false,true];_object setVariable ["fieldlink_speaker_source",objNull,true];};};
if (_action == "telemetry") exitWith {
 if (_unit == _source && {_value isEqualType []} && {count _value == 3} && {_value findIf {!(_x isEqualType 0) || {!finite _x}} < 0}) then {
  _value params ["_reportedEpoch","_elapsed","_duration"];
  if (_reportedEpoch == _epoch && {_elapsed >= 0} && {_duration >= 0} && {_duration <= 86400} && {_elapsed <= _duration+1}) then {_object setVariable ["fieldlink_speaker_elapsed",_elapsed,true];_object setVariable ["fieldlink_speaker_duration",_duration,true];};
 };
};
if (_action == "ended") exitWith {
 if (_unit == _source && {_value isEqualType 0} && {_value == _epoch} && {_object getVariable ["fieldlink_speaker_playing",false]} && {!(_object getVariable ["fieldlink_speaker_seatPaused",false])}) then {[_object,1,true] call FIELDLINK_FUNC(speaker,advance);};
};
if (!alive _unit || {_unit getVariable ["ACE_isUnconscious",false]} || {_unit distance _object > 5 && {vehicle _unit != _object}}) exitWith {};
private _controller = [_object] call FIELDLINK_FUNC(speaker,controller);
if (_action == "release") exitWith {if (!_vehicleRadio && {_controller == _unit}) then {_object setVariable ["fieldlink_speaker_controller",objNull,true];_object setVariable ["fieldlink_speaker_controlUntil",0,true];};};
if (_action == "claim") exitWith {
 if (!_vehicleRadio && {isNull _controller || {_controller == _unit}}) then {_object setVariable ["fieldlink_speaker_controller",_unit,true];_object setVariable ["fieldlink_speaker_controlUntil",serverTime+4,true];};
};
if (_action == "aux") exitWith {
 if (_vehicleRadio && {_unit == driver _object} && {_value isEqualType ""}) then {
  private _target = objectFromNetId _value;
  if (isPlayer _target && {alive _target} && {_target in crew _object}) then {_object setVariable ["fieldlink_speaker_aux",_target,true];_object setVariable ["fieldlink_speaker_auxDriver",_unit,true];};
 };
};
if (isNull _controller && {!_vehicleRadio} && {_action in ["belt","ground","pack"]}) then {_controller=_unit;_object setVariable ["fieldlink_speaker_controller",_unit,true];_object setVariable ["fieldlink_speaker_controlUntil",serverTime+4,true];};
if (_controller != _unit) exitWith {};
if (serverTime-(_unit getVariable ["fieldlink_speaker_actionAt",-1]) < 0.12) exitWith {};
_unit setVariable ["fieldlink_speaker_actionAt",serverTime];
private _wearer = attachedTo _object;
if (_action in ["belt","ground","pack"] && {_wearer isKindOf "CAManBase"} && {_wearer != _unit} && {alive _wearer}) exitWith {};
switch (_action) do {
    case "outside": {if (_vehicleRadio) then {_object setVariable ["fieldlink_speaker_outside",((([objNull,_object] call FIELDLINK_FUNC(voice,vehicleProfile)) select 1) in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR]) || {!(_object getVariable ["fieldlink_speaker_outside",false])},true];};};
    case "pack": {
        private _item = _object getVariable ["fieldlink_speaker_itemClass",""];
        if (getText (configFile >> "CfgWeapons" >> _item >> "fieldlink_speaker_class") != typeOf _object) then {_item = "";};
        if (_item == "") then {{if (getText (_x >> "fieldlink_speaker_class") == typeOf _object) exitWith {_item = configName _x;};} forEach ("getText (_x >> 'fieldlink_speaker_class') != ''" configClasses (configFile >> "CfgWeapons"));};
        if (_item == "" || {!(_unit canAdd _item)}) exitWith {};
        private _before = {_x == _item} count items _unit;
        _unit addItem _item;
        if (({_x == _item} count items _unit) > _before) then {if (!isNil "fieldlink_fnc_emp_convert") then {[_object,"*",_unit,_item] call fieldlink_fnc_emp_convert;};detach _object;deleteVehicle _object;};
    };
    case "useBelt": {
        if (!_vehicleRadio || {driver _object != _unit}) exitWith {};
        private _belt = (attachedObjects _unit select {_x isKindOf "fieldlink_speaker_charge6" && {(_x getVariable ["fieldlink_speaker_source",objNull]) == _unit}}) param [0,objNull];
        if (!isNull _belt && {[_belt,_object] call FIELDLINK_FUNC(speaker,transfer)}) then {_belt setVariable ["fieldlink_speaker_handoffVehicle",_object,true];_object setVariable ["fieldlink_speaker_beltOrigin",_belt,true];};
    };
    case "shuffle": {
        private _enabled = !(_object getVariable ["fieldlink_speaker_shuffle",false]);_object setVariable ["fieldlink_speaker_shuffle",_enabled,true];
        private _tracks = _object getVariable ["fieldlink_speaker_tracks",[]];private _order = [];{_order pushBack _forEachIndex;} forEach _tracks;
        if (_enabled) then {_order = _order call BIS_fnc_arrayShuffle;private _current = _object getVariable ["fieldlink_speaker_track",0];_order = [_current]+(_order-[_current]);};
        _object setVariable ["fieldlink_speaker_order",_order,true];
    };
    case "loop": {_object setVariable ["fieldlink_speaker_loop",!(_object getVariable ["fieldlink_speaker_loop",false]),true];};
    case "previous";case "next": {[_object,[-1,1] select (_action == "next"),false] call FIELDLINK_FUNC(speaker,advance);};
    case "seek": {if (_value isEqualType 0 && {finite _value} && {_value >= 0} && {_value <= (_object getVariable ["fieldlink_speaker_duration",0])}) then {_object setVariable ["fieldlink_speaker_seek",_value,true];_object setVariable ["fieldlink_speaker_seekSerial",(_object getVariable ["fieldlink_speaker_seekSerial",0])+1,true];};};
    case "library": {
        if !(_value isEqualType 0) exitWith {};
        if (count _names < 1 || {count _names > 4096} || {_value < 0} || {_value >= count _names} || {_value isNotEqualTo floor _value} || {_names findIf {!(_x isEqualType "") || {count _x > 96}} >= 0}) exitWith {};
        if (count _indices != count _names || {count _playlist > 96} || {_indices findIf {!(_x isEqualType 0) || {!finite _x} || {_x < 0} || {_x >= 65536} || {_x != floor _x}} >= 0}) exitWith {};
        if ((_unit getVariable ["fieldlink_voice_peerId",""]) == "") exitWith {};
        // One music source per client bounds upstream load and makes library ownership explicit.
        {if (_x isNotEqualTo _object && {(_x getVariable ["fieldlink_speaker_source",objNull]) == _unit}) then {_x setVariable ["fieldlink_speaker_playing",false,true];_x setVariable ["fieldlink_speaker_source",objNull,true];};} forEach fieldlink_speaker_objects;
        if ((_object getVariable ["fieldlink_broadcast_tuned",0])>0) then {_object setVariable ["fieldlink_broadcast_tuned",0,true];FIELDLINK_EXTENSION callExtension format ["broadcast_tune %1 0 0",_object getVariable ["fieldlink_speaker_id",0]];};
        _object setVariable ["fieldlink_speaker_seekSerial",0,true];
        _object setVariable ["fieldlink_speaker_source",_unit,true];
        _object setVariable ["fieldlink_speaker_sourceOwner",owner _unit];
        _object setVariable ["fieldlink_speaker_sourceUid",getPlayerUID _unit,true];
        _object setVariable ["fieldlink_speaker_finished",false,true];
        _object setVariable ["fieldlink_speaker_tracks",_names,true];
        _object setVariable ["fieldlink_speaker_indices",_indices,true];
        _object setVariable ["fieldlink_speaker_playlist",_playlist,true];
        _object setVariable ["fieldlink_speaker_track",_value,true];
        private _order = [];{_order pushBack _forEachIndex;} forEach _names;
        if (_object getVariable ["fieldlink_speaker_shuffle",false]) then {_order = [_value]+((_order-[_value]) call BIS_fnc_arrayShuffle);};
        _object setVariable ["fieldlink_speaker_order",_order,true];_object setVariable ["fieldlink_speaker_elapsed",0,true];_object setVariable ["fieldlink_speaker_duration",0,true];
        _object setVariable ["fieldlink_speaker_epoch",_epoch+1,true];
        _object setVariable ["fieldlink_speaker_playing",true,true];
    };
    case "play": {if (!isNull _source || {(_object getVariable ["fieldlink_broadcast_tuned",0])>0}) then {if (_object getVariable ["fieldlink_speaker_finished",false]) then {_object setVariable ["fieldlink_speaker_epoch",_epoch+1,true];_object setVariable ["fieldlink_speaker_finished",false,true];_object setVariable ["fieldlink_speaker_seekSerial",0,true];_object setVariable ["fieldlink_speaker_elapsed",0,true];};_object setVariable ["fieldlink_speaker_playing",true,true];};};
    case "pause": {_object setVariable ["fieldlink_speaker_playing",false,true];};
    case "off": {_object setVariable ["fieldlink_speaker_playing",false,true];_object setVariable ["fieldlink_speaker_source",objNull,true];};
    case "volume": {if (_value isEqualType 0 && {finite _value}) then {_object setVariable ["fieldlink_speaker_volume",(_value max 0) min 1,true];};};
    case "eq": {if (_value in [0,1,2,3,4]) then {_object setVariable ["fieldlink_speaker_eq",_value,true];};};
    case "belt": {
        if ((attachedObjects _unit) findIf {_x isKindOf "fieldlink_speaker_charge6" && {_x isNotEqualTo _object}} >= 0) exitWith {};
        detach _object;_object attachTo [_unit,[0,-0.23,0.02],"Pelvis",true];_object setDir 180;
    };
    case "ground": {detach _object;_object setPosATL (_unit modelToWorld [0,1,0]);_object setVectorUp surfaceNormal getPosATL _object;};

};

// Deliberate shared radio changes keep transferred music assigned to the vehicle.
if (_vehicleRadio && {_action in ["library","play","pause","off","previous","next","shuffle","loop","seek","volume","eq","outside","useBelt"]}) then {
 private _origin=_object getVariable ["fieldlink_speaker_beltOrigin",objNull];
 if (!isNull _origin) then {_origin setVariable ["fieldlink_speaker_handoffVehicle",objNull,true];_origin setVariable ["fieldlink_speaker_resumePlaying",false,true];_object setVariable ["fieldlink_speaker_beltOrigin",objNull,true];};
};
