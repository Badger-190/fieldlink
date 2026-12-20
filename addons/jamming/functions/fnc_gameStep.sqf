#include "\z\fieldlink\addons\main\script_function.hpp"
// Pure server game transition. No client may declare success. Status: -1 fail, 0 continue, 1 solved.
params ["_type","_p","_input","_now"];
private _status = 0;
private _a = _input param [0,-1];
switch (_type) do {
 case "circuit": {
  if (_a >= 0 && {_a == floor _a} && {_a < count (_p select 0)}) then {
   private _board = _p select 0;_board set [_a,[_board select _a] call fieldlink_fnc_jamming_rotate];
   if ((_p call fieldlink_fnc_jamming_connected) select 0) then {_status = 1;};
  };
 };
 case "tune": {
  if (_a in [0,1] && {count _input == 2}) then {_p set [2+_a,(_input select 1) max 0 min 100];};
  private _stable = abs ((_p select 0)-(_p select 2)) <= (_p select 4) && {abs ((_p select 1)-(_p select 3)) <= (_p select 4)};
  if (_stable) then {
   if ((_p select 5) < 0) then {_p set [5,_now];};
   if (_now-(_p select 5) >= 1.2) then {_status = 1;};
  } else {_p set [5,-1];};
 };
 case "sequence": {
  if (_a in [0,1,2,3] && {_now >= (_p select 2)+(count (_p select 0))*(_p select 3)+0.3}) then {
   if (_a != ((_p select 0) select (_p select 1))) then {_status = -1;} else {
    _p set [1,(_p select 1)+1];if ((_p select 1) >= count (_p select 0)) then {_status = 1;};
   };
  };
 };
 case "packet": {
  // Resolve arriving packets before accepting a late switch change.
  while {_status == 0 && {_now >= (_p select 3)+(_p select 4)}} do {
   private _packet = (_p select 1) select (_p select 2);
   if (((_p select 0) select (_packet select 0)) != (_packet select 1)) then {_status = -1;} else {
    _p set [2,(_p select 2)+1];_p set [3,(_p select 3)+(_p select 4)];
    if ((_p select 2) >= count (_p select 1)) then {_status = 1;};
   };
  };
  if (_status == 0 && {_a in [0,1,2]}) then {private _switches = _p select 0;_switches set [_a,((_switches select _a)+1) mod 3];};
 };
 case "timing": {
  if (_a == 0) then {
   private _position = [_p,_now] call fieldlink_fnc_jamming_timingPosition;
   if (abs (_position-(_p select 5)) > (_p select 2)/2) then {_status = -1;} else {
    _p set [4,(_p select 4)+1];_p set [0,_now];
    if ((_p select 4) >= (_p select 3)) then {_status = 1;} else {
     _p set [1,selectRandom ([3.6,4.8,6] select {_x != (_p select 1)})];
     _p set [5,selectRandom ([0.25,0.5,0.75] select {_x != (_p select 5)})];
     _p set [6,0.35+random 0.25];_p set [7,random 360];
    };
   };
  };
 };
};
if (_status == -1 && {_type in ["sequence","packet","timing"]}) then {
 private _budget = _p param [count _p-1];
 if ((_budget select 0) > 0) then {
  _budget set [0,(_budget select 0)-1];
  _status = 0;
  // No progress awarded. Retry the current packet/lock, keep the sequence input index.
  if (_type == "packet") then {_p set [3,_now];};
  if (_type == "timing") then {_p set [0,_now];};
 };
};
[_status,_p]
