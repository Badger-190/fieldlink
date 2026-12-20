#include "\z\fieldlink\addons\main\script_function.hpp"
// Runs on every machine so vehicle locality migration retains the outage.
private _published = missionNamespace getVariable ["fieldlink_emp_published",[]];
private _objects = _published + (missionNamespace getVariable ["fieldlink_emp_localPrevious",[]]);
_objects = _objects arrayIntersect _objects;
{
 private _object = _x;
 if (_object isKindOf "CAManBase" && {local _object}) then {[_object] call FIELDLINK_FUNC(emp,bind);};
 if (!isNull _object && {!(_object isKindOf "CAManBase")}) then {
  private _offline = [_object] call FIELDLINK_FUNC(main,empDisabled);
  private _before = _object getVariable ["fieldlink_emp_localSensors",[]];
  if (_offline && {_before isEqualTo []}) then {
   {private _name = _x select 0;private _enabled = (_object isVehicleSensorEnabled _name) param [0,[_name,true]];_before pushBack _enabled;_object enableVehicleSensor [_name,false];} forEach listVehicleSensors _object;
   _object setVariable ["fieldlink_emp_localSensors",_before];
  };
  if (!_offline && {_before isNotEqualTo []}) then {{_object enableVehicleSensor _x;} forEach _before;_object setVariable ["fieldlink_emp_localSensors",nil];};
 };
 if (local _object && {damage _object < 1} && {!(_object isKindOf "CAManBase")} && {[_object] call FIELDLINK_FUNC(main,empDisabled)}) then {
  private _hits = _object getVariable ["fieldlink_emp_repairHits",[]];
  if (_hits isNotEqualTo [] && {!(_object getVariable ["fieldlink_emp_damageApplied",false])}) then {[_object,_hits] call FIELDLINK_FUNC(emp,damageLocal);};
  _object engineOn false;
  _object setPilotLight false;
  if (_object isKindOf "Lamps_base") then {_object switchLight "OFF";};
 };
 } forEach _objects;
fieldlink_emp_localPrevious = +_published;
if (!hasInterface || {isNull player}) exitWith {};
[player] call FIELDLINK_FUNC(emp,bind);
private _curator = getAssignedCuratorLogic player;
if (!isNull _curator && {!(_curator getVariable ["fieldlink_emp_bound",false])}) then {
 _curator setVariable ["fieldlink_emp_bound",true];
 _curator addEventHandler ["CuratorObjectPlaced",{_this call FIELDLINK_FUNC(emp,zeus);}];
};
private _rows = player getVariable ["fieldlink_emp_outages",[]];
if (count _rows > 0) then {
 if ([player,hmd player] call FIELDLINK_FUNC(main,empDisabled)) then {player action ["NVGogglesOff",player];};
 if ([player,currentWeapon player] call FIELDLINK_FUNC(main,empDisabled)) then {player selectWeapon "";};
 private _optic = (primaryWeaponItems player) param [2,""];
 if (cameraView == "GUNNER" && {currentVisionMode player > 0} && {[player,_optic] call FIELDLINK_FUNC(main,empDisabled)}) then {player switchCamera "INTERNAL";};
 private _pointers = [(primaryWeaponItems player) param [1,""],(handgunItems player) param [1,""]];
 if ((_pointers findIf {[player,_x] call FIELDLINK_FUNC(main,empDisabled)}) >= 0) then {player action ["GunLightOff",player];player action ["IRLaserOff",player];};
};
private _gpsOff = ((assignedItems player) findIf {(([_x] call BIS_fnc_itemType) param [1,""]) in ["GPS","UAVTerminal"] && {[player,_x] call FIELDLINK_FUNC(main,empDisabled)}})>=0;
if (_gpsOff) then {
 if (isNil {player getVariable "fieldlink_emp_gpsBefore"}) then {player setVariable ["fieldlink_emp_gpsBefore",shownGPS];};
 showGPS false;player connectTerminalToUAV objNull;
} else {if (!isNil {player getVariable "fieldlink_emp_gpsBefore"}) then {showGPS (player getVariable "fieldlink_emp_gpsBefore");player setVariable ["fieldlink_emp_gpsBefore",nil];};};
private _uav = getConnectedUAV player;
if (!isNull _uav && {[_uav] call FIELDLINK_FUNC(main,empDisabled)}) then {player connectTerminalToUAV objNull;};
private _offlineUI = false;
private _radioDisplay = findDisplay FIELDLINK_RADIO_IDD;
if (!isNull _radioDisplay && {[player,missionNamespace getVariable ["fieldlink_radios_selected",""]] call FIELDLINK_FUNC(main,empDisabled)}) then {_radioDisplay closeDisplay 2;_offlineUI=true;};
{
 _x params ["_screen","_idd"];
 private _display = findDisplay _idd;
 private _item = missionNamespace getVariable ["fieldlink_uiItem"+_screen,""];
 if (!isNull _display && {_item != ""} && {[player,_item] call FIELDLINK_FUNC(main,empDisabled)}) then {_display closeDisplay 2;_offlineUI=true;};
} forEach [["Tablet",FIELDLINK_TABLET_IDD],["Phone",FIELDLINK_PHONE_IDD],["SignalTool",15550]];
if (_offlineUI) then {cutText ["Equipment offline: EMP damage","PLAIN DOWN",0.3];};
{
 private _target = _x;
 if (!isNull _target && {!(_target getVariable ["fieldlink_emp_repairAction",false])}) then {
  _target setVariable ["fieldlink_emp_repairAction",true];
  _target addAction ["Repair EMP electronics (10 seconds)",{params ["_target","_caller"];[_caller,_target] remoteExecCall [FIELDLINK_QFUNC(emp,repair),2];},nil,1.5,true,true,"","(_target getVariable ['fieldlink_emp_outages',[]] findIf {(_x select 2)=='repair'})>=0 && {(_target getVariable ['fieldlink_emp_repairHits',[]]) isEqualTo []} && {!(_target getVariable ['fieldlink_emp_repairBusy',false])}",4];
  if (!isNil "ace_interact_menu_fnc_createAction") then {
   private _action = ["fieldlink_emp_repair","Repair EMP electronics (10 seconds)","",{[_player,_target] remoteExecCall [FIELDLINK_QFUNC(emp,repair),2];},{(_target getVariable ['fieldlink_emp_outages',[]] findIf {(_x select 2)=='repair'})>=0 && {(_target getVariable ['fieldlink_emp_repairHits',[]]) isEqualTo []} && {!(_target getVariable ['fieldlink_emp_repairBusy',false])}}] call ace_interact_menu_fnc_createAction;
   [_target,0,["ACE_MainActions"],_action] call ace_interact_menu_fnc_addActionToObject;
   if (_target == player) then {[_target,1,["ACE_SelfActions"],_action] call ace_interact_menu_fnc_addActionToObject;};
  };
 };
} forEach ((missionNamespace getVariable ["fieldlink_emp_published",[]]) select {_x distance player < 15});
