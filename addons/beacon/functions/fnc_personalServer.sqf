#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_unit",objNull,[objNull]],["_action","",[""]],["_object",objNull,[objNull]],["_class","",[""]]];
if (!isServer || {!isRemoteExecuted} || {isNull _unit} || {remoteExecutedOwner != owner _unit} || {!isPlayer _unit} || {!alive _unit} || {_unit getVariable ["ACE_isUnconscious",false]}) exitWith {};
if (serverTime-(_unit getVariable ["fieldlink_personal_actionAt",-2]) < 0.6) exitWith {};
_unit setVariable ["fieldlink_personal_actionAt",serverTime];
private _notice = {params ["_text"];["notice",_text] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];};
private _activate = {
 params ["_beacon"];
 _beacon setVariable ["fieldlink_personal_activator",_unit,true];
 _beacon setVariable ["fieldlink_personal_epoch",serverTime,true];
 _beacon setVariable ["fieldlink_beacon_active",true,true];
 _beacon setVariable ["fieldlink_beacon_activation",(_beacon getVariable ["fieldlink_beacon_activation",0])+1,true];
};
if (_action in ["ground","belt"]) exitWith {
 if (!isNull objectParent _unit || {!(_class in items _unit)}) exitWith {};
 private _cfg = configFile >> "CfgWeapons" >> _class;
 if (getNumber (_cfg >> "fieldlink_personal") != 1) exitWith {};
 private _sideIndex = getNumber (_cfg >> "fieldlink_personal_side");
 if (_sideIndex < 0) then {_sideIndex = [west,east,independent,civilian] find side group _unit;};
 if (!(_sideIndex in [0,1,2,3])) exitWith {};
 private _bound = [_class,_sideIndex] call FIELDLINK_FUNC(beacon,personalVariant);
 if (_bound == "") exitWith {
  [{format ["Fieldlink invalid personal beacon side variants: %1",_class]}] call FIELDLINK_FUNC(main,rptLog);
  ["This beacon addon has no valid side-bound variants."] call _notice;
 };
 private _objectClass = [_cfg,"fieldlink_personal_object","fieldlink_personal_beacon"] call FIELDLINK_FUNC(main,equipmentClass);
 if (_action == "belt" && {!isNull (_unit getVariable ["fieldlink_personal_belt",objNull])}) exitWith {["A personal beacon is already attached to your belt."] call _notice;};
 private _surface = [];
 if (_action == "ground") then {_surface = [_unit,AGLToASL (_unit modelToWorld [0,1,0]),objNull] call fieldlink_fnc_radios_boosterSurface;};
 if (_action == "ground" && {_surface isEqualTo []}) exitWith {["No supporting surface ahead. Try a clear floor or ground."] call _notice;};
 private _beacon = createVehicle [_objectClass,getPosATL _unit,[],0,"CAN_COLLIDE"];
 if (isNull _beacon) exitWith {};
 private _before = {_x == _class} count items _unit;
 _unit removeItem _class;
 if (({_x == _class} count items _unit) >= _before) exitWith {deleteVehicle _beacon;["Inventory transfer failed. Try again."] call _notice;};
 if (!isNil "fieldlink_fnc_emp_convert") then {[_unit,_class,_beacon,"*"] call fieldlink_fnc_emp_convert;};
 _beacon setVariable ["fieldlink_personal_item",_bound,true];
 _beacon setVariable ["fieldlink_beacon_side",[west,east,independent,civilian] select _sideIndex,true];
 _beacon setVariable ["fieldlink_personal_red",true,true];
 private _texture = getText (_cfg >> "fieldlink_personal_texture");
 if (_texture != "") then {_beacon setObjectTextureGlobal [0,_texture];};
 [{format ["Fieldlink personal beacon deployed: %1 -> %2, returns %3",_class,_objectClass,_bound]}] call FIELDLINK_FUNC(main,rptLog);
 [_beacon] call fieldlink_fnc_beacon_register;
 if (_action == "belt") then {
  _beacon attachTo [_unit,[0.19,-0.02,-0.08],"Pelvis",true];
  _unit setVariable ["fieldlink_personal_belt",_beacon,true];
 } else {[_beacon,_surface select 0,_surface select 1,getDir _unit] call fieldlink_fnc_radios_boosterSnap;};
 [_beacon] call _activate;
 ["Personal rescue beacon active. Red and IR SOS enabled."] call _notice;
};
if (isNull _object || {!(_object isKindOf "fieldlink_personal_beacon")} || {_unit distance _object > FIELDLINK_PERSONAL_INTERACTION_RANGE} || {!alive _object} || {isObjectHidden _object} || {(_object getVariable ["fieldlink_beacon_lock",[]]) isNotEqualTo []}) exitWith {};
private _wearer = attachedTo _object;
if (!isNull _wearer && {_wearer isNotEqualTo _unit} && {alive _wearer}) exitWith {};
switch (_action) do {
 case "activate": {if (!(_object getVariable ["fieldlink_beacon_active",false])) then {[_object] call _activate;};};
 case "stop": {_object setVariable ["fieldlink_beacon_active",false,true];};
 case "red": {
  private _red = !(_object getVariable ["fieldlink_personal_red",true]);
  _object setVariable ["fieldlink_personal_red",_red,true];
  [["Red SOS disabled. IR SOS remains enabled while transmitting.","Red SOS enabled."] select _red] call _notice;
 };
 case "pickup": {
  private _item = _object getVariable ["fieldlink_personal_item",""];
  if (_item == "" || {!(_unit canAdd _item)}) exitWith {["Not enough inventory space for this beacon."] call _notice;};
  private _before = {_x == _item} count items _unit;
  _unit addItem _item;
  if (({_x == _item} count items _unit) <= _before) exitWith {["Inventory transfer failed. Beacon remains deployed."] call _notice;};
  // Server serializes pickup; removal prevents a second caller from acquiring it.
  _object setVariable ["fieldlink_beacon_active",false,true];
  if (!isNull _wearer) then {_wearer setVariable ["fieldlink_personal_belt",objNull,true];detach _object;};
  if (!isNil "fieldlink_fnc_emp_convert") then {[_object,"*",_unit,_item] call fieldlink_fnc_emp_convert;};
  deleteVehicle _object;
 };
 case "attach": {
  if (!isNull _wearer || {!isNull objectParent _unit} || {!isNull (_unit getVariable ["fieldlink_personal_belt",objNull])}) exitWith {};
  _object attachTo [_unit,[0.19,-0.02,-0.08],"Pelvis",true];
  _unit setVariable ["fieldlink_personal_belt",_object,true];
  _object setVariable ["fieldlink_personal_activator",_unit,true];
 };
 case "move": {
  if (!isNull objectParent _unit) exitWith {};
  if ((fieldlink_beacon_locks findIf {((_x getVariable ["fieldlink_beacon_lock",[]]) param [0,objNull]) isEqualTo _unit}) >= 0) exitWith {};
  if (!isNull _wearer) then {
   private _surface = [_unit,AGLToASL (_unit modelToWorld [0,1,0]),objNull] call fieldlink_fnc_radios_boosterSurface;
   if (_surface isNotEqualTo []) then {detach _object;_wearer setVariable ["fieldlink_personal_belt",objNull,true];[_object,_surface select 0,_surface select 1,getDir _unit] call fieldlink_fnc_radios_boosterSnap;};
  };
  if (!isNull attachedTo _object) exitWith {["No safe surface to detach onto."] call _notice;};
  _object setVariable ["fieldlink_beacon_active",false,true];
  fieldlink_beacon_token = fieldlink_beacon_token+1;
  _object setVariable ["fieldlink_beacon_lock",[_unit,fieldlink_beacon_token,serverTime,"move"],true];
  fieldlink_beacon_locks pushBackUnique _object;
  ["begin",[_object,fieldlink_beacon_token,"move"]] remoteExecCall ["fieldlink_fnc_beacon_response",owner _unit];
 };
};
