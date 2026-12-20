#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_elapsed"];
if (_elapsed < 0) exitWith {["pending","",-1,0]};
if (_elapsed < FIELDLINK_PHONE_DIAL_DURATION) exitWith {["dial","dialtone",0,_elapsed]};
private _t = _elapsed-FIELDLINK_PHONE_DIAL_DURATION;
if (_elapsed < FIELDLINK_PHONE_ANSWER_END) exitWith {
 private _index = floor (_t/(FIELDLINK_PHONE_RINGBACK_DURATION+FIELDLINK_PHONE_RINGBACK_GAP));
 private _offset = _t-_index*(FIELDLINK_PHONE_RINGBACK_DURATION+FIELDLINK_PHONE_RINGBACK_GAP);
 ["dial",["","callwaiting"] select (_offset < FIELDLINK_PHONE_RINGBACK_DURATION),_index+1,_offset]
};
if (_elapsed < FIELDLINK_PHONE_ANSWER_END+FIELDLINK_PHONE_UNREACHABLE_DURATION) exitWith {["unreachable","unreachable",4,_elapsed-FIELDLINK_PHONE_ANSWER_END]};
["done","",5,0]
