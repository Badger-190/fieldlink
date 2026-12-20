#include "\z\fieldlink\addons\main\script_function.hpp"
["fieldlink_jamming_mode","LIST",["Jamming mode","Realism: receiver interference with terrain shielding and signal strength. Arcade: distance and directional coverage without terrain probes."],["Fieldlink Jamming","Reception"],[[0,1],["Arcade","Realism"],1],1] call CBA_fnc_addSetting;
["fieldlink_jamming_strength","SLIDER",["Jamming strength","Global interference multiplier. Zero disables radio interference without removing jammer objects or hacking."],["Fieldlink Jamming","Reception"],[0,2,1,2],1] call CBA_fnc_addSetting;
["fieldlink_jamming_hackTime","SLIDER",["Hack time limit","Seconds to solve the circuit puzzle. Does not change puzzle difficulty."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[5,120,15,0],1] call CBA_fnc_addSetting;
["fieldlink_jamming_retryDelay","SLIDER",["Hack retry delay","Seconds before retrying a failed or cancelled attempt."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[0,30,5,0],1] call CBA_fnc_addSetting;
["fieldlink_jamming_hackGrid","SLIDER",["Hacking grid size","Grid width and height, from 3x3 to 6x6. Applies to new attempts."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[3,6,4,0],1] call CBA_fnc_addSetting;
["fieldlink_jamming_hackDual","CHECKBOX",["Allow dual outputs","New puzzles may have one or two outputs. All outputs must connect to the input."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],false,1] call CBA_fnc_addSetting;
["fieldlink_hacking_enable_circuit","CHECKBOX",["Enable circuit routing","Include circuit routing in the random minigame selection."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],true,1] call CBA_fnc_addSetting;
["fieldlink_hacking_enable_tune","CHECKBOX",["Enable signal tuning","Include signal tuning in the random minigame selection."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],true,1] call CBA_fnc_addSetting;
["fieldlink_hacking_enable_sequence","CHECKBOX",["Enable sequence capture","Include sequence capture in the random minigame selection."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],true,1] call CBA_fnc_addSetting;
["fieldlink_hacking_enable_packet","CHECKBOX",["Enable packet routing","Include packet routing in the random minigame selection."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],true,1] call CBA_fnc_addSetting;
["fieldlink_hacking_enable_timing","CHECKBOX",["Enable timing locks","Include timing locks in the random minigame selection."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],true,1] call CBA_fnc_addSetting;
["fieldlink_hacking_tuneTolerance","SLIDER",["Signal tuning tolerance","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[2,15,5,0],1] call CBA_fnc_addSetting;
["fieldlink_hacking_sequenceLength","SLIDER",["Sequence capture length","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[3,9,5,0],1] call CBA_fnc_addSetting;
["fieldlink_hacking_packetCount","SLIDER",["Packets to route","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[2,8,4,0],1] call CBA_fnc_addSetting;
["fieldlink_hacking_packetInterval","SLIDER",["Seconds per packet","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[1,4,2,1],1] call CBA_fnc_addSetting;
["fieldlink_hacking_timingLocks","SLIDER",["Timing locks required","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[1,6,3,0],1] call CBA_fnc_addSetting;
["fieldlink_hacking_timingWindow","SLIDER",["Timing lock window (fraction of sweep)","Applies to new attempts. Tune alongside the shared hack time limit."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[0.08,0.4,0.2,2],1] call CBA_fnc_addSetting;

{
 _x params ["_type","_label"];
 ["fieldlink_hacking_"+_type+"Mistakes","SLIDER",[_label+" mistakes allowed","Applies to new attempts. Zero fails on the first mistake; three permits three mistakes and fails on the fourth. Timeout always fails."],[FIELDLINK_SETTINGS_HACKING,"Puzzles"],[0,3,0,0],1] call CBA_fnc_addSetting;
} forEach [["sequence","Sequence capture"],["packet","Packet routing"],["timing","Timing locks"]];
