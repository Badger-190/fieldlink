#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {if (isNil "fieldlink_jamming_registry") then {fieldlink_jamming_registry = createHashMap; fieldlink_jamming_nextId = 1;};};
if (isServer) then {
 fieldlink_jamming_propagation = scriptNull;
 [{
  if (scriptDone fieldlink_jamming_propagation) then {fieldlink_jamming_propagation = [] spawn FIELDLINK_FUNC(jamming,propagation);};
 },0.25] call CBA_fnc_addPerFrameHandler;
 addMissionEventHandler ["EntityRespawned",{params ["_new"];_new setVariable ["fieldlink_hacking_intelSent",nil];}];
};
if (hasInterface) then {
 [FIELDLINK_JAMMING_CATEGORY,"moveConfirm","Confirm jammer placement",{["confirm"] call fieldlink_fnc_jamming_move},{false},[FIELDLINK_KEY_ENTER,[false,true,false]]] call CBA_fnc_addKeybind;
 [FIELDLINK_JAMMING_CATEGORY,"moveCancel","Cancel jammer movement",{["cancel"] call fieldlink_fnc_jamming_move},{false},[FIELDLINK_KEY_BACKSPACE,[false,true,false]]] call CBA_fnc_addKeybind;
 [FIELDLINK_JAMMING_CATEGORY,"moveLeft","Rotate jammer left",{["left"] call fieldlink_fnc_jamming_move},{false},[FIELDLINK_KEY_LEFT,[false,true,false]]] call CBA_fnc_addKeybind;
 [FIELDLINK_JAMMING_CATEGORY,"moveRight","Rotate jammer right",{["right"] call fieldlink_fnc_jamming_move},{false},[FIELDLINK_KEY_RIGHT,[false,true,false]]] call CBA_fnc_addKeybind;
 call fieldlink_fnc_jamming_zeusWatch;
 addMissionEventHandler ["EachFrame",{
  if (fieldlink_jamming_visible) then {
   private _dialog = findDisplay 15550;
   if (!isNull _dialog) then {[_dialog] call fieldlink_fnc_jamming_detectDraw;};
   private _hud = uiNamespace getVariable ["fieldlink_jamming_hud",displayNull];
   if (!isNull _hud) then {[_hud,true] call fieldlink_fnc_jamming_detectDraw;};
  };
 }];
 fieldlink_jamming_visible = false; fieldlink_jamming_small = false; fieldlink_jamming_reading = [];
 fieldlink_jamming_nextScan = 0;
 [FIELDLINK_JAMMING_CATEGORY,"detector","Open / move Signal Tool",{[] call fieldlink_fnc_jamming_open;true},{false},[0x22,[true,true,false]]] call CBA_fnc_addKeybind;
};
[fieldlink_fnc_jamming_tick,0.5] call CBA_fnc_addPerFrameHandler;

[fieldlink_fnc_jamming_intelProtectTick,0.25] call CBA_fnc_addPerFrameHandler;
