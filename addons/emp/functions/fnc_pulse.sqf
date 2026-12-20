#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-only API. One scheduled job per activation, no frame handler world scans.
params ["_position",["_radius",500],["_power",100],["_mode",-1],["_targets",[true,true,true]],["_effects",true],["_protected",[]]];
if (!isServer) exitWith {};
if (!canSuspend) exitWith {_this spawn FIELDLINK_FUNC(emp,pulse);};
if (_position isEqualType objNull) then {_position = getPosASL _position;};
if (!(_position isEqualType []) || {count _position != 3} || {(_position findIf {!(_x isEqualType 0) || {!finite _x}}) >= 0}) exitWith {};
_radius = _radius max 1 min 10000;_power = _power max 0 min 100;
if (_mode < 0) then {_mode = missionNamespace getVariable ["fieldlink_emp_mode",1];};
if (_effects) then {[_position,_radius] remoteExecCall [FIELDLINK_QFUNC(emp,effects),0];};
private _objects = nearestObjects [ASLToAGL _position,["AllVehicles","Thing","House","Lamps_base"],_radius,true];
{
 private _object = _x;
 if (!(_object in _protected) && {!((objectParent _object) in _protected)} && {!((attachedTo _object) in _protected)} && {!isNull _object} && {_object isKindOf "CAManBase" || {damage _object < 1}}) then {
  private _distance = (getPosASL _object) vectorDistance _position;
  private _exposure = _power * (1 - (_distance / _radius)) max 0;
  private _person = _object isKindOf "CAManBase";
  private _profile = [_object,"",_mode] call FIELDLINK_FUNC(emp,profile);
  private _category = _profile select 3;
  private _cfg = configOf _object;
  private _equipment = (_category == "equipment") && {getNumber (_cfg >> "fl_emp_electronic") == 1 || {(toLower typeOf _object find "fieldlink_") == 0} || {_object in (missionNamespace getVariable ["fieldlink_radios_towerObjects",createHashMap] call {values _this})} || {_object isKindOf "Lamps_base"}};
  if (!_person && {(_category != "equipment" && {_targets select 0}) || {_equipment && {_targets select 1}}}) then {
   private _effective = _exposure * (1 - (_profile select 0)/100);
   if (_effective >= (missionNamespace getVariable ["fieldlink_emp_failureThreshold",10]) && {(_profile select 0)<100}) then {[_object,"*",_profile,_effective] call FIELDLINK_FUNC(emp,apply);if (_effects) then {[getPosASL _object,40,true] remoteExecCall [FIELDLINK_QFUNC(emp,effects),0];};};
  };
  if (!_person && {_targets select 2} && {_category != "equipment"}) then {
    private _resistance = getNumber (_cfg >> "fl_emp_intercom_resistance");
    if (!isNumber (_cfg >> "fl_emp_intercom_resistance")) then {_resistance = (_profile select 0)+20;};
    _resistance = _object getVariable ["fl_emp_intercom_resistance",_resistance];
    if (_resistance < 0) then {_resistance = (_profile select 0)+20;};
    private _interference = _exposure*(1-((_resistance max 0 min 100)/100));
    if (_interference >= (missionNamespace getVariable ["fieldlink_emp_intercomThreshold",30])) then {[_object,"intercom",_profile,_interference] call FIELDLINK_FUNC(emp,apply);};
  };
  if (_targets select 1) then {
   {
    private _class = _x;
    if ([_class] call FIELDLINK_FUNC(emp,electronic)) then {
     private _itemProfile = [_object,_class,_mode] call FIELDLINK_FUNC(emp,profile);
     private _effective = _exposure*(1-(_itemProfile select 0)/100);
     private _parent = objectParent _object;
     if (_person && {!isNull _parent} && {!isTurnedOut _object}) then {
      private _protection = ([_parent,"",_mode] call FIELDLINK_FUNC(emp,profile)) select 0;
      _effective = _effective*(1-_protection/100);
     };
     if (_effective >= (missionNamespace getVariable ["fieldlink_emp_failureThreshold",10]) && {(_itemProfile select 0)<100}) then {[_object,_class,_itemProfile,_effective] call FIELDLINK_FUNC(emp,apply);};
    };
   } forEach ([_object] call FIELDLINK_FUNC(emp,items));
  };
 };
 uiSleep 0.005;
} forEach _objects;
[{format ["Fieldlink EMP pulse complete: objects=%1 radius=%2 power=%3 mode=%4",count _objects,_radius,_power,_mode]}] call FIELDLINK_FUNC(main,rptLog);
