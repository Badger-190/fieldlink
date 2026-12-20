#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer || {is3DEN}) exitWith {};
private _found = createHashMap;
private _stations = (missionNamespace getVariable ["fieldlink_radios_worldStations",[]]) select {!isNull _x};
fieldlink_radios_worldStations = _stations;
private _started = diag_tickTime;
private _tracked = (missionNamespace getVariable ["fieldlink_radios_worldObjects",[]]) select {!isNull _x};
fieldlink_radios_worldObjects = _tracked;
private _objects = _stations + _tracked + allUnits + allDeadMen;
_objects = _objects arrayIntersect _objects;
{
 private _object = _x;
 private _entries = [];
 private _placed = _object isKindOf "fieldlink_radio_station";
 private _man = _object isKindOf "CAManBase";
 private _classes = if (_man) then {[_object] call FIELDLINK_FUNC(radios,inventory)} else {itemCargo _object};
 if (_placed) then {_classes = [getText (configOf _object >> "fieldlink_radioClass")];};
 if (!_man && {!_placed}) then {private _identity = _object getVariable ["fieldlink_radios_identity",""];if (_identity != "") then {_classes pushBackUnique _identity;};};
 {
  private _class = _x;
  if (!([_object,_class] call FIELDLINK_FUNC(main,empDisabled)) && {getNumber (configFile >> "CfgWeapons" >> _class >> "fieldlink_radios_item") == 1 && {_man || {_placed && {damage _object < 1}} || {!_placed && {alive _object}}}}) then {
   private _band = parseNumber (([_class] call FIELDLINK_FUNC(radios,base)) == FIELDLINK_LR_BASE);
   private _key = if (_placed) then {"placed:"+netId _object} else {_class};
   // Generic radios have no saved tuning. Numbered identities preserve their server state.
   if (!_placed && {[_class] call FIELDLINK_FUNC(radios,isPrototype)}) then {_key = netId _object+":"+_class;};
   private _state = FIELDLINK_VAR(radios,states) getOrDefault [_class,[_class] call FIELDLINK_FUNC(radios,defaults)];
   private _scan = [];
   if (_placed) then {
    private _profile = _object getVariable ["fieldlink_worldProfile",[]];
    if (_profile isEqualTo []) then {
     private _plan = parseSimpleArray (_object getVariable ["fieldlink_worldPlan","[]"]);
     if (count _plan == 5) then {_profile = ([_band]+_plan) call FIELDLINK_FUNC(radios,worldProfile);};
     if (_profile isEqualTo []) then {
      _profile = [[_class] call FIELDLINK_FUNC(radios,defaults),[]];(_profile select 0) set [9,true];
      if (_plan isNotEqualTo []) then {[{format ["Fieldlink placed radio %1 has invalid attributes; using default tuning",netId _object]}] call FIELDLINK_FUNC(main,rptLog);};
     };
     _object setVariable ["fieldlink_worldProfile",_profile];
    };
    _state = _profile select 0;_scan = _profile select 1;
   };
   private _old = fieldlink_radios_world getOrDefault [_key,[]];
   private _peer = _old param [4,0];
   if (_peer == 0) then {_peer = fieldlink_radios_worldNext;fieldlink_radios_worldNext = _peer+1;};
   if (_peer < 9000000) then {
    _found set [_key,[_object,_class,+_state,+_scan,_peer,_band]];
    _entries pushBack [_key,getText (configFile >> "CfgWeapons" >> _class >> "displayName"),_band,_peer toFixed 0];
    _state params ["_p","_a","_lp","_cp","_la","_ca","_v"];
    private _position = getPosASL _object;
    if (_man) then {_position = eyePos _object;} else {
        // Emit from the physical model, not its ground-level origin.
        private _box = boundingBoxReal _object;
        _position = AGLToASL (_object modelToWorldVisual [0,0,(((_box select 1) select 2) * 0.5) max 0.1]);
    };
    private _range = [_object,_class] call FIELDLINK_FUNC(radios,range);
    private _cabin = [_object] call FIELDLINK_FUNC(voice,vehicleProfile);
    private _vehicleId = [netId (_cabin select 0),"-"] select isNull (_cabin select 0);
    FIELDLINK_EXTENSION callExtension format ["field_radio %1 %2 %3 %4 %5 %6 %14 %15 %7 %8 %9 %10 %11 1 %12 %13",_peer toFixed 0,_vehicleId,_position select 0,_position select 1,_position select 2,parseNumber (_state select 9),_p,[-1,parseNumber _cp] select _lp,_a,[-1,parseNumber _ca] select _la,_v/10,_range,[_class] call FIELDLINK_FUNC(radios,maxChannel),_cabin select 1,parseNumber (_cabin select 2)];
    FIELDLINK_EXTENSION callExtension format ["radio_scan_peer %1 %2 %3",_peer toFixed 0,count _scan,(_scan apply {format ["%1 %2 %3",_x select 0,_x select 1,_x select 2]}) joinString " "];
    FIELDLINK_VAR(radios,vehicleReceivers) set [_peer toFixed 0,[_object,_class]];
   };
  };
 } forEach (_classes arrayIntersect _classes);
 if (_entries isNotEqualTo (_object getVariable ["fieldlink_worldEntries",[]])) then {
  _object setVariable ["fieldlink_worldEntries",_entries,true];
  [{format ["Fieldlink physical radio emitters: object=%1 entries=%2",typeOf _object,_entries]}] call FIELDLINK_FUNC(main,rptLog);
 };
} forEach (_objects arrayIntersect _objects);
{
 if (!(_x in _found)) then {
  FIELDLINK_EXTENSION callExtension format ["revoke %1",(_y select 4) toFixed 0];
  FIELDLINK_VAR(radios,vehicleReceivers) deleteAt ((_y select 4) toFixed 0);
  private _object = _y select 0;
  if (!isNull _object && {!(_object in _objects)}) then {_object setVariable ["fieldlink_worldEntries",[],true];};
 };
} forEach fieldlink_radios_world;
fieldlink_radios_world = _found;
{
 private _unit = _x;
 private _handset = _unit getVariable ["fieldlink_handset",[]];
 if (_handset isNotEqualTo []) then {
  private _record = _found getOrDefault [_handset select 0,[]];
  if (_record isEqualTo [] || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious",false]} || {lifeState _unit == "INCAPACITATED"} || {!isNull objectParent _unit} || {_unit distance (_record select 0) > 5} || {(_record select 0) != (_handset select 1)}) then {_handset = [];} else {_handset = [_handset select 0]+_record;};
  if (_handset isNotEqualTo (_unit getVariable ["fieldlink_handset",[]])) then {_unit setVariable ["fieldlink_handset",_handset,true];};
 };
 private _bindings = [];
 {
  private _class = _unit getVariable [_x,""];
  _bindings pushBack ((_found getOrDefault [_class,[]]) param [4,0]);
 } forEach ["fieldlink_radios_shortActive","fieldlink_radios_longActive"];
 FIELDLINK_EXTENSION callExtension format ["field_bind %1 %2 %3 %4",owner _unit,(_bindings select 0) toFixed 0,(_bindings select 1) toFixed 0,(_handset param [5,0]) toFixed 0];
} forEach allPlayers;

if (missionNamespace getVariable [FIELDLINK_QVAR(main,rptDebug),false]) then {
 private _ms = (diag_tickTime-_started)*1000;
 fieldlink_radios_worldPeakMs = _ms max (missionNamespace getVariable ["fieldlink_radios_worldPeakMs",0]);
 if (diag_tickTime >= (missionNamespace getVariable ["fieldlink_radios_worldNextLog",0])) then {
  fieldlink_radios_worldNextLog = diag_tickTime+10;
  [{format ["Fieldlink world update: candidates=%1 receivers=%2 peakMs=%3 fpsMin=%4",count _objects,count _found,fieldlink_radios_worldPeakMs,diag_fpsMin]}] call FIELDLINK_FUNC(main,rptLog);
  fieldlink_radios_worldPeakMs = 0;
 };
};
