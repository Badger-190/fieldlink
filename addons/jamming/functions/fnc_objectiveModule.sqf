#include "\z\fieldlink\addons\main\script_function.hpp"
// Module-owned mission configuration; intentionally not CBA settings.
params [["_logic",objNull]];
if (!isServer || {is3DEN} || {isNull _logic} || {_logic getVariable ["fieldlink_hacking_initialized",false]}) exitWith {};
_logic setVariable ["fieldlink_hacking_initialized",true];
[_logic] spawn {
 params ["_logic"];
 waitUntil {sleep 0.1;!isNil "fieldlink_radios_towerObjects" && {!isNil "fieldlink_jamming_registry"}};
 switch (typeOf _logic) do {
  case "fieldlink_towerHackModule": {
   // Wait for discovery instead of binding an arbitrary object before terrain towers exist.
   waitUntil {sleep 0.1;missionNamespace getVariable ["fieldlink_radios_nextTowerScan",0] > 0 && {!(missionNamespace getVariable ["fieldlink_radios_towerScanRunning",true])}};
   private _tower = [getPosATL _logic,100] call fieldlink_fnc_jamming_findTower;
   if (isNull _tower) exitWith {[{"Fieldlink Tower Hack: no eligible tower within 100 m."}] call FIELDLINK_FUNC(main,rptLog);};
   if (!isNull (_tower getVariable ["fieldlink_hacking_anchor",objNull])) exitWith {
    _logic setVariable ["fieldlink_hacking_target",_tower getVariable "fieldlink_hacking_anchor",true];
    [{"Fieldlink Tower Hack: duplicate tower module, first configuration retained."}] call FIELDLINK_FUNC(main,rptLog);
   };
   if (isNil "fieldlink_hacking_anchorGroup" || {isNull fieldlink_hacking_anchorGroup}) then {fieldlink_hacking_anchorGroup = createGroup [sideLogic,true];};
   private _anchor = fieldlink_hacking_anchorGroup createUnit ["Logic",getPosATL _tower,[],0,"NONE"];
   if (isNull _anchor) exitWith {[{"Fieldlink Tower Hack: could not create access anchor."}] call FIELDLINK_FUNC(main,rptLog);};
   _anchor setVariable ["fieldlink_hacking_kind","tower",true];
   _anchor setVariable ["fieldlink_hacking_tower",_tower];
   // Replicate geometry, not a terrain-object reference, for client/JIP proximity.
   _anchor setVariable ["fieldlink_hacking_bounds",[getPosWorld _tower,vectorDir _tower,vectorUp _tower,boundingBoxReal _tower],true];
   _anchor setVariable ["fieldlink_hacking_duration",((_logic getVariable ["RecoveryMinutes",10]) max 5 min 120)*60];
   _anchor setVariable ["fieldlink_hacking_missionLong",_logic getVariable ["Permanent",false]];
   _anchor setVariable ["fieldlink_hacking_disabled",_tower getVariable ["fieldlink_hacking_disabled",false],true];
   _tower setVariable ["fieldlink_hacking_anchor",_anchor];
   _logic setVariable ["fieldlink_hacking_target",_anchor,true];
   if (isNil "fieldlink_hacking_targets") then {fieldlink_hacking_targets = [];};
   fieldlink_hacking_targets pushBackUnique _anchor;publicVariable "fieldlink_hacking_targets";
   [{format ["Fieldlink Tower Hack: module %1 bound to %2 at %3",vehicleVarName _logic,typeOf _tower,getPosATL _tower]}] call FIELDLINK_FUNC(main,rptLog);
  };
  case "fieldlink_communicationIntelModule": {
   private _title = _logic getVariable ["Title","Communication Intel"];
   private _body = _logic getVariable ["Contents",""];
   private _audio = [_logic] call fieldlink_fnc_jamming_intelModuleAudio;
   // Keep the module record for event rewards and register directly synced props too.
   [_logic,_title,_body,true,_audio] call fieldlink_fnc_jamming_intelRegister;
   {
    if (!(_x isKindOf "Logic") && {!(_x isKindOf "EmptyDetector")} && {!(_x isKindOf "Man")}) then {
     [_x,_title,_body,false,_audio] call fieldlink_fnc_jamming_intelRegister;
    };
   } forEach synchronizedObjects _logic;
  };
  case "fieldlink_hackingEventModule": {
   if (isNil "fieldlink_hacking_eventModules") then {fieldlink_hacking_eventModules = [];};
   fieldlink_hacking_eventModules pushBackUnique _logic;
   {
    if (_x isKindOf "EmptyDetector" && {!(_x getVariable ["fieldlink_hacking_bound",false])}) then {
     _x setVariable ["fieldlink_hacking_bound",true];
     private _statements = triggerStatements _x;
     private _repeat = (triggerActivation _x) select 2;
     _x setVariable ["fieldlink_hacking_repeat",_repeat];
     _x setTriggerActivation ["NONE","PRESENT",_repeat];
     _x setTriggerTimeout [0,0,0,false];_x setTriggerInterval 0.1;
     _x setTriggerStatements ["thisTrigger getVariable ['fieldlink_hacking_pulse',false]",_statements select 1,_statements select 2];
     if (isNil "fieldlink_hacking_triggers") then {fieldlink_hacking_triggers = [];};
     fieldlink_hacking_triggers pushBackUnique _x;
    };
   } forEach synchronizedObjects _logic;
  };
 };
};
