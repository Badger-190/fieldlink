#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_type","_now"];
private _game = switch (_type) do {
 case "tune": {[15+random 70,15+random 70,0,0,(missionNamespace getVariable ["fieldlink_hacking_tuneTolerance",5]) max 2 min 15,-1]};
 case "sequence": {
  private _sequence = [];
  for "_i" from 1 to (round (missionNamespace getVariable ["fieldlink_hacking_sequenceLength",5]) max 3 min 9) do {_sequence pushBack (floor random 4);};
  [_sequence,0,_now,0.55]
 };
 case "packet": {
  private _packets = [];
  for "_i" from 1 to (round (missionNamespace getVariable ["fieldlink_hacking_packetCount",4]) max 2 min 8) do {
   private _dest = floor random 3;
   _packets pushBack [floor random 3,_dest,(_dest+1+floor random 2) mod 3];
  };
  [[0,0,0],_packets,0,_now,(missionNamespace getVariable ["fieldlink_hacking_packetInterval",2]) max 1 min 4]
 };
 case "timing": {[_now,selectRandom [3.6,4.8,6],(missionNamespace getVariable ["fieldlink_hacking_timingWindow",0.2]) max 0.08 min 0.4,round (missionNamespace getVariable ["fieldlink_hacking_timingLocks",3]) max 1 min 6,0,selectRandom [0.25,0.5,0.75],0.35+random 0.25,random 360]};
 default {call fieldlink_fnc_jamming_puzzle};
};

if (_type in ["sequence","packet","timing"]) then {
 private _allowed = round (missionNamespace getVariable ["fieldlink_hacking_"+_type+"Mistakes",0]) max 0 min 3;
 _game pushBack [_allowed,_allowed];
};
_game
