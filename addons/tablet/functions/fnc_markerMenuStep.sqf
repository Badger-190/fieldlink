#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure transition policy for the cTab menu progression. Caller owns UI and commit.
params ["_payload","_action","_value","_stamp"];
private _p = +_payload; private _stage = "main";private _commit = false;
switch (_action) do {
 case "quickDot": {_p set [1,21];_p set [3,-1];_p set [4,0];_commit = true;};
 case "show": {_stage = _value;};
 case "type": {
  if (count _p > 10) then {_p resize 10;};
  _p set [1,_value];_p set [3,-1];_p set [4,0];if (count _p > 9) then {_p set [9,0];};
  if (_value < 7 || {_value in [52,53]}) then {_stage = "formation";} else {
   if (_value < 14) then {_stage = "direction";} else {
    if (_value in [21,35]) then {_stage = "text";} else {_commit = true;};
   };
  };
 };
 case "formation": {_p set [4,_value];_stage = ["direction","individual"] select (_value == 0 && {(_p select 1) == 0});};
 case "heading": {_p set [3,_value];_commit = true;};
 case "prefix": {_p set [2,_value+_stamp];_commit = true;};
 case "label": {_p set [2,if (count _value > 64) then {_value select [0,64]} else {_value}];_commit = true;};
};
if (_commit && {(_p select 2) == ""} && {_action != "label"}) then {_p set [2,_stamp];};
[_stage,_commit,_p]
