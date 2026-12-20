#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode",["_arg",objNull]];
if (_mode in ["open","tuneOpen"]) exitWith {
 [{_this call FIELDLINK_FUNC(broadcast,ui);},[["openNow","tuneOpenNow"] select (_mode=="tuneOpen"),_arg]] call CBA_fnc_execNextFrame;
};
if (_mode in ["openNow","tuneOpenNow"]) exitWith {
 if ((!isNull findDisplay 17900) || {isNull _arg}) exitWith {};
 uiNamespace setVariable ["fieldlink_broadcast_open",[_arg,_mode == "tuneOpenNow"]];
 private _parent=findDisplay 312;
 if (isNull _parent) then {createDialog "fieldlink_broadcast_dialog";} else {_parent createDisplay "fieldlink_broadcast_dialog";};
};
if (_mode == "close") exitWith {
 uiNamespace setVariable ["fieldlink_broadcast_display",displayNull];
 [false] call FIELDLINK_FUNC(broadcast,input);
 private _open=uiNamespace getVariable ["fieldlink_broadcast_open",[objNull,false]];
 if (!isNull (_open select 0)) then {
  if (_open select 1) then {[player,_open select 0,"release"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];} else {[_open select 0,"release"] call FIELDLINK_FUNC(broadcast,request);};
 };
};
private _d=if (_mode == "load") then {_arg} else {uiNamespace getVariable ["fieldlink_broadcast_display",displayNull]};if (isNull _d) exitWith {};
if (_mode in ["keyDown","keyUp"]) exitWith {
 _arg params ["_display","_key",["_shift",false],["_ctrl",false],["_alt",false]];
 if (_mode == "keyUp") then {if (_key == (_d getVariable ["micKey",-1])) then {[false] call FIELDLINK_FUNC(broadcast,input);};} else {
  private _binding=["Fieldlink","fieldlink_broadcast_talk"] call CBA_fnc_getKeybind;
  if (!isNil "_binding" && {[_key,[_shift,_ctrl,_alt],_binding select 8] call FIELDLINK_FUNC(radios,pttKeyMatch)}) then {_d setVariable ["micKey",_key];[true] call FIELDLINK_FUNC(broadcast,input);};
 };false
};
if (_mode == "load") exitWith {
 uiNamespace setVariable ["fieldlink_broadcast_display",_d];
 _d setVariable ["lastReply",diag_tickTime];
 private _open=uiNamespace getVariable ["fieldlink_broadcast_open",[objNull,false]];
 _d setVariable ["object",_open select 0];_d setVariable ["receiver",_open select 1];_d setVariable ["page",0];
 private _make={params ["_class","_id","_text","_x","_y","_w","_h"];private _c=_d ctrlCreate [_class,_id];_c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlSetText _text;_c ctrlCommit 0;_c};
 private _bg=["RscText",-1,"",.08,.06,.84,.88] call _make;_bg ctrlSetBackgroundColor [.035,.05,.035,1];
 ["RscText",-1,["FIELDLINK / BROADCAST STATION","FIELDLINK / RADIO STATIONS"] select (_open select 1),.11,.08,.75,.04] call _make;
 private _status=["fieldlink_broadcast_status",17920,"Connecting...",.11,.82,.78,.10] call _make;_status ctrlSetFontHeight (safeZoneH*.018);
 private _button={params ["_label","_verb","_x","_y","_w"];private _c=["RscButton",-1,_label,_x,_y,_w,.04] call _make;_c setVariable ["verb",_verb];_c ctrlAddEventHandler ["ButtonClick",{[(_this select 0) getVariable "verb"] call FIELDLINK_FUNC(broadcast,ui);}];};
 if (_open select 1) then {
  ["SCAN","scan",.11,.125,.20] call _button;
  ["BACK TO MUSIC","music",.73,.125,.14] call _button;
  ["RscListbox",17910,"",.11,.18,.78,.45] call _make;
  ["RscText",-1,"Manual broadcast frequency (88-108 MHz)",.11,.66,.5,.04] call _make;
  ["RscEdit",17903,str ((_open select 0) getVariable ["fieldlink_broadcast_tuned",100]),.63,.66,.24,.04] call _make;
  ["TUNE SELECTED","tuneSelected",.11,.73,.23] call _button;["TUNE FREQUENCY","tuneManual",.37,.73,.23] call _button;["LOCAL MUSIC","local",.63,.73,.24] call _button;
 } else {
  private _p=(_open select 0) getVariable ["fieldlink_broadcast_profile",["",100,5000,false,true]];
  { _x params ["_label","_id","_value","_xpos","_width"];["RscText",-1,_label,_xpos,.14,_width,.03] call _make;["RscEdit",_id,_value,_xpos,.18,_width,.04] call _make;} forEach [["Station name",17902,_p select 0,.11,.34],["MHz",17903,str (_p select 1),.47,.14],["Range (metres)",17904,str (_p select 2),.63,.24]];
  private _r=["RscCheckbox",17905,"",.11,.245,.025,.03] call _make;_r cbSetChecked (_p select 3);["RscText",-1,"Realism (off = Arcade)",.14,.24,.27,.04] call _make;
  private _m=["RscCheckbox",17906,"",.43,.245,.025,.03] call _make;_m cbSetChecked (_p select 4);["RscText",-1,"Live microphone",.46,.24,.22,.04] call _make;
  ["SAVE SETUP","configure",.69,.24,.18] call _button;
  ["RscText",-1,"Server library",.11,.30,.36,.03] call _make;["RscText",-1,"Broadcast queue",.51,.30,.36,.03] call _make;
  ["RscListbox",17910,"",.11,.34,.36,.29] call _make;["RscListbox",17911,"",.51,.34,.36,.29] call _make;
  { _x call _button;} forEach [["ADD TO QUEUE","enqueue",.11,.65,.17],["REFRESH LIBRARY","refreshLibrary",.30,.65,.17],["REMOVE TRACK","remove",.51,.65,.17],["CLOSE","exit",.70,.65,.17],["PREV PAGE","pagePrev",.11,.70,.17],["NEXT PAGE","pageNext",.30,.70,.17],["PREV TRACK","previous",.51,.70,.17],["NEXT TRACK","next",.70,.70,.17],["PLAY","play",.11,.76,.17],["PAUSE","pause",.30,.76,.17],["REPEAT","repeat",.51,.76,.17],["SHUFFLE","shuffle",.70,.76,.17]];
  _d displayAddEventHandler ["KeyDown",{["keyDown",_this] call FIELDLINK_FUNC(broadcast,ui)}];_d displayAddEventHandler ["KeyUp",{["keyUp",_this] call FIELDLINK_FUNC(broadcast,ui)}];
  _d displayAddEventHandler ["MouseButtonDown",{params ["_d","_button","","","_shift","_ctrl","_alt"];["keyDown",[_d,FIELDLINK_KEY_MOUSE_BASE+_button,_shift,_ctrl,_alt]] call FIELDLINK_FUNC(broadcast,ui)}];
  _d displayAddEventHandler ["MouseButtonUp",{params ["_d","_button"];["keyUp",[_d,FIELDLINK_KEY_MOUSE_BASE+_button]] call FIELDLINK_FUNC(broadcast,ui)}];
 };
 ["refresh",_d] call FIELDLINK_FUNC(broadcast,ui);
 if !(_open select 1) then {[_open select 0,"claim"] call FIELDLINK_FUNC(broadcast,request);};
};
private _object=_d getVariable ["object",objNull];private _receiver=_d getVariable ["receiver",false];
if (isNull _object || {!alive player}) exitWith {_d closeDisplay 0;};
if (_mode == "exit") exitWith {_d closeDisplay 0;};
if (_mode == "music") exitWith {_d closeDisplay 0;[{["open",_this] call FIELDLINK_FUNC(speaker,ui);},_object] call CBA_fnc_execNextFrame;};
private _send={params ["_action",["_value",[]]];[_object,_action,_value,_d getVariable ["page",0]] call FIELDLINK_FUNC(broadcast,request);};
if (_mode == "configure") then {["configure",[ctrlText (_d displayCtrl 17902),parseNumber ctrlText (_d displayCtrl 17903),parseNumber ctrlText (_d displayCtrl 17904),cbChecked (_d displayCtrl 17905),cbChecked (_d displayCtrl 17906)]] call _send;};
if (_mode in ["play","pause","next","previous","repeat","shuffle"]) then {[_mode] call _send;};
if (_mode == "refreshLibrary") then {["refresh"] call _send;};
if (_mode == "enqueue") then {private _at=lbCurSel (_d displayCtrl 17910);if (_at>=0) then {["enqueue",(_d getVariable ["indices",[]]) param [_at,-1]] call _send;};};
if (_mode == "remove") then {["remove",lbCurSel (_d displayCtrl 17911)] call _send;};
if (_mode in ["pagePrev","pageNext"]) then {private _page=(_d getVariable ["page",0])+([-1,1] select (_mode=="pageNext"));_d setVariable ["page",(_page max 0) min floor ((((_d getVariable ["total",0])-1) max 0)/64)];["view"] call _send;};
if (_mode in ["tuneSelected","tuneManual","local"]) then {
 private _frequency=parseNumber ctrlText (_d displayCtrl 17903);
 if (_mode=="tuneSelected") then {private _at=lbCurSel (_d displayCtrl 17910);_frequency=(_d getVariable ["frequencies",[]]) param [_at,-1];};
 if (_mode=="local") then {_frequency=0;};
 ["tune",_frequency] call _send;
};
// Discovery is explicit and client-local. Periodic UI refresh only reads this snapshot.
if (_receiver && {_mode == "scan"}) then {
 private _snapshot=[_object,missionNamespace getVariable ["fieldlink_broadcast_stations",[]]] call FIELDLINK_FUNC(broadcast,scan);
 missionNamespace setVariable ["fieldlink_broadcast_scanResults",_snapshot];
 _d setVariable ["notice",format ["Scan complete: %1 station(s). Scan again to find new stations.",count (_snapshot select 0)]];
 [{format ["Fieldlink broadcast scan completed: %1 stations.",count (_snapshot select 0)]}] call FIELDLINK_FUNC(main,rptLog);
};
private _snapshot=missionNamespace getVariable ["fieldlink_broadcast_scanResults",[[],[]]];
private _rows=if (_receiver) then {
 _d setVariable ["frequencies",_snapshot select 0];_snapshot select 1
} else {_d getVariable ["catalog",[]]};
private _list=_d displayCtrl 17910;
if (str _rows != (_list getVariable ["rows",""])) then {private _selected=lbCurSel _list;lbClear _list;{_list lbAdd _x;} forEach _rows;_list lbSetCurSel ((_selected max 0) min (count _rows-1));_list setVariable ["rows",str _rows];};
if (!_receiver) then {
 private _queue=_object getVariable ["fieldlink_broadcast_queue",[]];private _list=_d displayCtrl 17911;private _track=_object getVariable ["fieldlink_broadcast_track",0];
 private _key=str [_queue,_track];
 if (_key != (_list getVariable ["rows",""])) then {private _selected=lbCurSel _list;lbClear _list;{_list lbAdd ((["","> "] select (_forEachIndex==_track))+(_x select 1));} forEach _queue;_list lbSetCurSel ((_selected max 0) min (count _queue-1));_list setVariable ["rows",_key];};
 (_d displayCtrl 17920) ctrlSetText format ["%1 | %2 | Repeat %3 | Shuffle %4 | Mic: %5",_d getVariable ["notice","Connecting..."],_object getVariable ["fieldlink_broadcast_status","Ready"],_object getVariable ["fieldlink_broadcast_repeat",false],_object getVariable ["fieldlink_broadcast_shuffle",false],["hold your Broadcast station microphone key","ON AIR"] select fieldlink_broadcast_held];
} else {(_d displayCtrl 17920) ctrlSetText format ["Tuned: %1 MHz | %2 | Use existing music controls for volume, mute and playback.",_object getVariable ["fieldlink_broadcast_tuned",0],_d getVariable ["notice","Press Scan to find stations. Results stay until you scan again."]];};
