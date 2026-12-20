#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d"];
private _g = _d displayCtrl 15551;private _pos = ctrlPosition _g;private _w = _pos select 2;private _h = _pos select 3;
if (!(_d getVariable ["hackBuilt",false])) then {
 _d setVariable ["hackBuilt",true];_d setVariable ["gameBuilt",""];
 // Keep the header and group so dragging still works. Replace only screen contents.
 {if (ctrlIDC _x != 15552 && {ctrlIDC _x != 15558}) then {ctrlDelete _x;};} forEach (allControls _d select {ctrlParentControlsGroup _x isEqualTo _g});
 (_d displayCtrl 15558) ctrlSetText FIELDLINK_QPATH(jamming,ui\tool.paa);
 private _make = {
  params ["_class","_id","_text","_x","_y","_cw","_ch",["_font",0.024]];
  private _c = _d ctrlCreate [_class,_id,_g];_c ctrlSetPosition [_x*_w,_y*_h,_cw*_w,_ch*_h];_c ctrlSetText _text;
  _c ctrlSetFont "RobotoCondensedBold";_c ctrlSetFontHeight (_h*_font);_c ctrlSetTextColor [0.94,0.91,0.8,1];_c ctrlCommit 0;_c
 };
 ["RscText",-1,"SIGNAL TOOL",0.205,0.16,0.59,0.035,0.024] call _make;
 ["RscText",15600,"JAMMER ACCESS",0.205,0.20,0.40,0.04,0.031] call _make;
 ["fieldlink_jamming_centeredText",15601,"",0.62,0.20,0.17,0.04,0.032] call _make;
 ["RscProgress",15602,"",0.21,0.25,0.58,0.012] call _make;
 ["fieldlink_jamming_centeredText",15603,"",0.205,0.28,0.59,0.04,0.024] call _make;
 for "_i" from 0 to 35 do {
  private _cx = 0.24+(_i mod 4)*0.13;private _cy = 0.36+floor (_i/4)*0.087;
  {private _c = ["RscText",15700+_i*5+_forEachIndex,"",_cx+(_x select 0),_cy+(_x select 1),_x select 2,_x select 3] call _make;} forEach [[0.057,0,0.009,0.042],[0.061,0.037,0.06,0.006],[0.057,0.04,0.009,0.04],[0,0.037,0.06,0.006],[0.053,0.034,0.017,0.012]];
  private _c = ["fieldlink_jamming_tile",15620+_i,"",_cx,_cy,0.122,0.081] call _make;
  _c ctrlSetBackgroundColor [0,0,0,0];_c ctrlSetActiveColor [1,0.7,0.2,0.1];
  _c setVariable ["cell",_i];_c ctrlAddEventHandler ["ButtonClick",{["rotate",(_this select 0) getVariable "cell"] call fieldlink_fnc_jamming_hackAction;}];
 };
 ["fieldlink_jamming_centeredText",15604,"IN",0,0,0.09,0.025,0.018] call _make;
 ["fieldlink_jamming_centeredText",15605,"OUT",0,0,0.09,0.025,0.018] call _make;
 ["fieldlink_jamming_centeredText",15609,"OUT 2",0,0,0.09,0.025,0.018] call _make;
 ["fieldlink_jamming_centeredText",15606,"Click tiles to rotate. Connect IN to OUT.",0.205,0.73,0.59,0.035,0.019] call _make;
 private _main = ["fieldlink_jamming_button",15607,"BEGIN HACK",0.205,0.44,0.59,0.045,0.027] call _make;
 _main ctrlAddEventHandler ["ButtonClick",{[["begin","controls"] select ((missionNamespace getVariable ["fieldlink_jamming_hackResult",""]) == "success")] call fieldlink_fnc_jamming_hackAction;}];
 private _back = ["fieldlink_jamming_button",15608,"BACK / CANCEL",0.205,0.51,0.59,0.035,0.022] call _make;
 _back ctrlAddEventHandler ["ButtonClick",{["back"] call fieldlink_fnc_jamming_hackAction;}];
};
private _state = missionNamespace getVariable ["fieldlink_jamming_hackBoard",[]];
private _result = missionNamespace getVariable ["fieldlink_jamming_hackResult","ready"];
private _active = count _state >= 9;
private _type = if (_active) then {_state select 4} else {""};
private _goal = missionNamespace getVariable ["fieldlink_hacking_goal","jammer"];
(_d displayCtrl 15600) ctrlSetText (switch (_goal) do {case "disable": {"RELAY SHUTDOWN"};case "restore": {"RELAY RESTORE"};case "intel": {"INTEL ACCESS"};default {"JAMMER ACCESS"};});
private _preparing = _active && {serverTime < (_state select 9)};
private _circuit = _active && {!_preparing} && {_type == "circuit"};
private _cooldown = ((missionNamespace getVariable ["fieldlink_jamming_retryAt",0])-serverTime) max 0;
private _remaining = if (_active) then {(((_state select 2)-serverTime) max 0) min (_state select 8)} else {missionNamespace getVariable ["fieldlink_jamming_hackTime",15]};
(_d displayCtrl 15601) ctrlSetText format ["%1s",ceil _remaining];
(_d displayCtrl 15602) progressSetPosition (_remaining/(if (_active) then {_state select 8} else {missionNamespace getVariable ["fieldlink_jamming_hackTime",15]}));
(_d displayCtrl 15603) ctrlSetText (if (_active) then {"ROTATE TILES TO CONNECT"} else {switch (_result) do {case "success": {"ACCESS GRANTED"};case "failed": {format ["ACCESS DENIED | RETRY %1s",ceil _cooldown]};case "waiting": {"CONNECTING..."};case "cancel": {"ATTEMPT CANCELLED"};default {"Complete a challenge to gain access."};}});
private _main = _d displayCtrl 15607;_main ctrlShow (!_active);_main ctrlEnable (_cooldown <= 0 && {_result != "waiting"});
_main ctrlSetText (["BEGIN HACK",["DONE","OPEN JAMMER CONTROLS"] select (_goal == "jammer")] select (_result == "success"));
// Idle/result actions sit in the empty screen centre; cancellation stays below an active board.
private _back = _d displayCtrl 15608;
_back ctrlSetPosition [0.205*_w,([0.51,0.79] select _active)*_h,0.59*_w,0.035*_h];
_back ctrlCommit 0;
(_d displayCtrl 15606) ctrlShow _active;
{(_d displayCtrl _x) ctrlShow (_active || {_result != "success"});} forEach [15601,15602];
{(_d displayCtrl _x) ctrlShow _active;} forEach [15604,15605];
{(_d displayCtrl _x) ctrlShow _circuit;} forEach [15604,15605];
private _linked = [];private _board = [];private _n = 4;
(_d displayCtrl 15609) ctrlShow false;
if (_circuit) then {
 private _p = _state select 3;_n = _p select 5;_board = _p select 0;_linked = (_p call fieldlink_fnc_jamming_connected) select 1;
 {
  _x params ["_cell","_edge","_id"];
  private _cw = 0.52/_n;private _ch = 0.348/_n;
  private _cx = 0.24+(_cell mod _n)*_cw;private _cy = 0.36+floor (_cell/_n)*_ch;
  private _xy = switch (_edge) do {case 1: {[_cx+_cw/2-0.045,_cy-0.028]};case 2: {[_cx+_cw-0.006,_cy+_ch/2-0.012]};case 4: {[_cx+_cw/2-0.045,_cy+_ch-0.005]};default {[_cx-0.085,_cy+_ch/2-0.012]};};
  (_d displayCtrl _id) ctrlSetPosition [(_xy select 0)*_w,(_xy select 1)*_h];(_d displayCtrl _id) ctrlCommit 0;
  } forEach ([[ _p select 1,_p select 2,15604]] + ((_p select 6) apply {[_x select 0,_x select 1,[15605,15609] select ((_p select 6) find _x)]}));
 (_d displayCtrl 15609) ctrlShow (count (_p select 6) == 2);
 (_d displayCtrl 15605) ctrlSetText (["OUT","OUT 1"] select (count (_p select 6) == 2));
 (_d displayCtrl 15606) ctrlSetText (["Connect IN to OUT.","Connect IN to BOTH outputs."] select (count (_p select 6) == 2));
};
for "_i" from 0 to 35 do {
  private _visible = _circuit && {_i < count _board};
 private _cw = 0.52/_n;private _ch = 0.348/_n;
 private _cx = 0.24+(_i mod _n)*_cw;private _cy = 0.36+floor (_i/_n)*_ch;
 private _tile = _d displayCtrl (15620+_i);
 _tile ctrlShow _visible;
 _tile ctrlSetPosition [_cx*_w,_cy*_h,_cw*0.94*_w,_ch*0.93*_h];_tile ctrlCommit 0;
 for "_arm" from 0 to 4 do {
  private _c = _d displayCtrl (15700+_i*5+_arm);
  private _on = _visible && {_arm == 4 || {(floor ((_board select _i)/(2^_arm))) mod 2 == 1}};
    private _shape = [[0.44,0,0.07,0.48],[0.47,0.425,0.46,0.07],[0.44,0.46,0.07,0.46],[0,0.425,0.46,0.07],[0.41,0.39,0.13,0.14]] select _arm;
  _c ctrlSetPosition [(_cx+(_shape select 0)*_cw)*_w,(_cy+(_shape select 1)*_ch)*_h,(_shape select 2)*_cw*_w,(_shape select 3)*_ch*_h];_c ctrlCommit 0;
  _c ctrlShow _on;
  _c ctrlSetBackgroundColor ([[0.9,0.86,0.72,1],[1,0.66,0.12,1]] select (_i in _linked));
 };
};

[_d,_state,_active && {!_preparing},_type] call fieldlink_fnc_jamming_gameDraw;

if (_preparing) then {
 (_d displayCtrl 15603) ctrlSetText format ["GET READY: %1",ceil ((_state select 9)-serverTime)];
 (_d displayCtrl 15606) ctrlSetText "Challenge starts after the countdown.";
};
