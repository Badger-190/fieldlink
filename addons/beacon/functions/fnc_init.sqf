#include "\z\fieldlink\addons\main\script_function.hpp"
if (isServer) then {
 fieldlink_beacon_locks = [];fieldlink_beacon_token = 0;
 fieldlink_beacon_registry = [];fieldlink_beacon_nextId = 1;
};
if (hasInterface) then {
 addMissionEventHandler ["Draw3D",{
  private _target = missionNamespace getVariable ["fieldlink_hacking_selected",objNull];
  if (!isNull findDisplay 15550 && {(missionNamespace getVariable ["fieldlink_tool_app",""]) == "hacking"} && {!(missionNamespace getVariable ["fieldlink_jamming_hackView",false])} && {[player,_target] call fieldlink_fnc_jamming_hackEligible}) then {
   drawIcon3D ["\A3\ui_f\data\map\markers\military\circle_CA.paa",[1,0.7,0.2,1],getPosATL _target,1,1,0,[_target] call fieldlink_fnc_jamming_hackLabel,1,0.035,"RobotoCondensed"];
  };
 }];
 // Keep rescue polling independent of inventory UI callbacks and their arguments.
 [{
  if (!isNull player && {alive player} && {([player,"SignalTool"] call FIELDLINK_FUNC(main,deviceItem) != "")}) then {["scan"] call fieldlink_fnc_beacon_request;};
 },0.5] call CBA_fnc_addPerFrameHandler;
 {
  _x params ["_name","_label","_key"];
  [["Fieldlink","Rescue Beacons"],"beacon"+_name,_label,compile format ["['%1'] call fieldlink_fnc_beacon_placement",_name],{false},[_key,[false,true,false]]] call CBA_fnc_addKeybind;
 } forEach [["confirm","Confirm beacon placement",FIELDLINK_KEY_ENTER],["cancel","Cancel beacon placement",FIELDLINK_KEY_BACKSPACE],["left","Rotate beacon left",FIELDLINK_KEY_LEFT],["right","Rotate beacon right",FIELDLINK_KEY_RIGHT]];
};
[fieldlink_fnc_beacon_tick,0.5] call CBA_fnc_addPerFrameHandler;

[fieldlink_fnc_beacon_personalTick,0.5] call CBA_fnc_addPerFrameHandler;
if (hasInterface) then {[fieldlink_fnc_beacon_personalClient,0.5] call CBA_fnc_addPerFrameHandler;[fieldlink_fnc_beacon_personalLights,0.03] call CBA_fnc_addPerFrameHandler;};
if (isServer) then {addMissionEventHandler ["EntityKilled",{params ["_unit"];if (_unit isKindOf "CAManBase") then {[_unit] call fieldlink_fnc_beacon_personalBind;};}];};
