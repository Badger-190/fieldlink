#include "\z\fieldlink\addons\main\script_function.hpp"
// Valid CT_WEBBROWSER events (Bohemia CT_WEBBROWSER documentation).
// HEMTT 1.24 lacks these events and its ignore list compares command names.
// Named event values avoid only these false positives, preserving other event checks.
private _browserPageEvent = "PageLoaded";
private _browserDialogEvent = "JSDialog";
disableSerialization;
params [["_action","",[""]],["_argument",objNull]];
if (_action == "unload") exitWith {if (uiNamespace getVariable ["fieldlink_speaker_listenOnly",false]) exitWith {};private _object=uiNamespace getVariable ["fieldlink_speaker_object",objNull];if (!isNull _object) then {[player,_object,"release"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];};};
if (_action == "wheel") exitWith {
 params ["_action","_event"];private _browser=(findDisplay 7860) displayCtrl 7867;
 if (!isNull _browser) then {[_browser,["ExecJS",format ["window.Player&&window.Player.wheel(%1);",-80*(_event select 1)]]] call fieldlink_speaker_browserAction;};
};
if (_action == "nearby") exitWith {
 private _near = fieldlink_speaker_objects select {!isNull _x && {alive _x} && {_x distance player <= 200} && {_x getVariable ["fieldlink_speaker_playing",false]}};
 private _ranked = _near apply {[player distance _x,netId _x,_x]}; _ranked sort true;
 if (_ranked isNotEqualTo []) then {
  [{["listenNow",_this] call fieldlink_fnc_speaker_ui;},(_ranked select 0) select 2] call CBA_fnc_execNextFrame;
 };
};
if (_action == "open") exitWith {
    // Let scroll/ACE interaction finish before creating the dialog.
    [{["openNow",_this] call fieldlink_fnc_speaker_ui;},_argument] call CBA_fnc_execNextFrame;
};
if (_action in ["openNow","listenNow"]) exitWith {
    if (dialog || {isNull _argument} || {player distance _argument > 200 && {vehicle player != _argument}}) exitWith {};
    uiNamespace setVariable ["fieldlink_speaker_listenOnly",_action == "listenNow"];
    uiNamespace setVariable ["fieldlink_speaker_object",_argument];
    uiNamespace setVariable ["fieldlink_speaker_library",isNull (_argument getVariable ["fieldlink_speaker_source",objNull])];
    uiNamespace setVariable ["fieldlink_speaker_playlistIndex",0];
    if !(createDialog "fieldlink_speaker_dialog") then {hintSilent "Unable to open BBB speaker controls.";};
};
private _display = if (_action == "load") then {_argument} else {findDisplay 7860};
if (isNull _display) exitWith {};
private _object = uiNamespace getVariable ["fieldlink_speaker_object",objNull];
if (isNull _object || {player distance _object > 200 && {vehicle player != _object}} || {!alive player}) exitWith {closeDialog 0;};
private _browser = _display displayCtrl 7867;
if (_action == "load") exitWith {
 private _c = _display ctrlCreate ["fieldlink_speaker_browser",7867];
 _c ctrlSetPosition [safeZoneX+safeZoneW*0.12,safeZoneY+safeZoneH*0.12,safeZoneW*0.76,safeZoneH*0.76];_c ctrlCommit 0;
 _display setVariable ["own",true];_display setVariable ["page",0];
 _display setVariable ["playlist",0];_display setVariable ["track",0];
 _c ctrlAddEventHandler ["MouseZChanged",{["wheel",_this] call fieldlink_fnc_speaker_ui;}];
 _c ctrlAddEventHandler [_browserPageEvent,{[_this select 0,["ExecJS","window.Player&&window.Player.boot();"]] call fieldlink_speaker_browserAction;}];
 _c ctrlAddEventHandler [_browserDialogEvent,{
  params ["_c","_confirm","_message"];
  if (count _message < 2048) then {[_c,parseSimpleArray _message] spawn {
   disableSerialization;params ["_c","_event"];uiSleep .001;
   if (!isNull _c) then {["event",_event] call fieldlink_fnc_speaker_ui;};
  };};true
 }];
 [_c,["OpenDataAsURL",(["document","Music",FIELDLINK_QPATH(speaker,player.html)] call FIELDLINK_FUNC(main,uiProvider))]] call fieldlink_speaker_browserAction;
 [_c,FIELDLINK_QPATH(speaker,player.html),"fieldlink_speaker_browserAction","Music"] call FIELDLINK_FUNC(main,uiDocumentWatch);
 ["layout","Music",_display,[]] call FIELDLINK_FUNC(main,uiProvider);
};
if (isNull _browser) exitWith {};
private _op = "";private _value = 0;
if (_action == "event" && {_argument isEqualType []} && {count _argument == 2}) then {_op = _argument select 0;_value = _argument select 1;};
if (_op == "ready") then {_browser setVariable ["ready",true];};
private _listenOnly = uiNamespace getVariable ["fieldlink_speaker_listenOnly",false];
if (!_listenOnly && {diag_tickTime >= (_display getVariable ["claimAt",0])}) then {[player,_object,"claim"] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];_display setVariable ["claimAt",diag_tickTime+1];};
if (_op in ["own","shared"]) then {_display setVariable ["own",_op == "own"];_display setVariable ["page",0];_display setVariable ["track",0];};
if (_op == "playlist" && {_value isEqualType 0} && {_value >= 0} && {_value < 32}) then {_display setVariable ["playlist",floor _value];_display setVariable ["page",0];_display setVariable ["track",0];};
private _own = _display getVariable ["own",true];
private _playlists = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music playlists");
private _pi = (_display getVariable ["playlist",0]) min ((count _playlists-1) max 0);
private _query = [-1,_pi] select (!_own);
private _total = parseNumber (FIELDLINK_EXTENSION callExtension format ["music count %1",_query]);
private _page = _display getVariable ["page",0];
if (_op == "pageNext") then {_page=_page+1;};if (_op == "pagePrevious") then {_page=_page-1;};
_page=(_page max 0) min (floor (((_total-1) max 0)/64));_display setVariable ["page",_page];
private _names = parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["music list %1 %2",_query,_page*64]);
private _indices = parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["music indices %1 %2",_query,_page*64]);
if (_op == "track" && {_value isEqualType 0} && {_value >= 0} && {_value < count _names}) then {_display setVariable ["track",floor _value];};
private _row = (_display getVariable ["track",0]) min ((count _names-1) max 0);
private _send = {if (_listenOnly) exitWith {};params ["_command",["_v",0],["_n",[]],["_i",[]],["_p",""]];[player,_object,_command,_v,_n,_i,_p] remoteExecCall [FIELDLINK_QFUNC(speaker,server),2];};
private _source = _object getVariable ["fieldlink_speaker_source",objNull];
if (_op != "" && {_op != "ready"}) then {_display setVariable ["notice",""];};
if (_op == "stations" && {!isNil "fieldlink_fnc_broadcast_ui"}) exitWith {closeDialog 0;[{["tuneOpen",_this] call fieldlink_fnc_broadcast_ui;},_object] call CBA_fnc_execNextFrame;};
switch (_op) do {
 case "mutePlayer": {
  private _uid = if (isNull _source) then {""} else {getPlayerUID _source};
  if (_uid != "") then {
   private _list = +((call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_speaker_mutedPlayers",[]]);
   private _i = _list findIf {(_x select 0) == _uid};
   if (_i < 0) then {_list pushBack [_uid,name _source];} else {_list deleteAt _i;};
   (call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_speaker_mutedPlayers",_list];call FIELDLINK_FUNC(main,storageFlush);
  };
 };
 case "unmutePlayer": {
  if (_value isEqualType "") then {
   private _list = ((call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_speaker_mutedPlayers",[]]) select {(_x select 0) != _value};
   (call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_speaker_mutedPlayers",_list];call FIELDLINK_FUNC(main,storageFlush);
  };
 };
 case "rescan": {private _result=FIELDLINK_EXTENSION callExtension "music rescan";_display setVariable ["notice",["Library refresh requested. New songs appear when scanning finishes.",_result] select (_result != "OK")];};
 case "personalSource": {
  if (_value isEqualType 0) then {private _found = fieldlink_speaker_objects select {(_x getVariable ["fieldlink_speaker_id",0]) == _value && {player distance _x <= 200}};
   if (_found isNotEqualTo []) then {["release"] call _send;uiNamespace setVariable ["fieldlink_speaker_object",_found select 0];_display setVariable ["claimAt",0];};};
 };
 case "personalVolume": {if (_value isEqualType 0 && {finite _value} && {_value >= 0} && {_value <= 100}) then {_object setVariable ["fieldlink_speaker_personalVolume",_value/100];};};
 case "personalMute": {_object setVariable ["fieldlink_speaker_personalMute",!(_object getVariable ["fieldlink_speaker_personalMute",false])];};
 case "createPlaylist": {if (_value isEqualType "" && {count _value <= 80}) then {private _result=FIELDLINK_EXTENSION callExtension ("music create "+_value);if (_result != "OK") then {_display setVariable ["notice",_result];};};};
 case "deletePlaylist": {if (_value isEqualType "" && {_value in _playlists} && {_value != "Main folder"}) then {private _result=FIELDLINK_EXTENSION callExtension ("music delete "+_value);_display setVariable ["notice",[_result,"Playlist removed. Songs preserved in My Music."] select (_result == "OK")];};};
 case "addCurrent": {if (_value isEqualType "" && {_value in _playlists} && {_value != "Main folder"}) then {private _result=FIELDLINK_EXTENSION callExtension format ["music addCurrent %1 %2",_object getVariable ["fieldlink_speaker_id",0],_value];_display setVariable ["notice",[_result,"Current song copied to playlist."] select (_result == "OK")];};};
 case "defaultTheme": {if (getPlayerUID player == FIELDLINK_PHONE_RESERVED_UID && {_value isEqualType true}) then {(call FIELDLINK_FUNC(main,storageNamespace)) setVariable ["fieldlink_useDefaultTheme",_value];call FIELDLINK_FUNC(main,storageFlush);};};
 case "play": {
  if (_names isEqualTo []) exitWith {_display setVariable ["notice","No tracks found. Choose your music folder in Configure Addons."];};
  if !((parseSimpleArray (FIELDLINK_EXTENSION callExtension "music_connection")) param [0,false]) exitWith {_display setVariable ["notice","Music relay disconnected."];};
  private _allNames=[];private _allIndices=[];
  for "_offset" from 0 to ((_total-1) min 4095) step 64 do {
   _allNames append parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["music list %1 %2",_query,_offset]);
   _allIndices append parseSimpleArray (FIELDLINK_EXTENSION callExtension format ["music indices %1 %2",_query,_offset]);
  };
  ["library",_page*64+_row,_allNames,_allIndices,if (_own) then {"My Music"} else {_playlists param [_pi,""]}] call _send;
 };
 case "toggle": {[(["play","pause"] select (_object getVariable ["fieldlink_speaker_playing",false]))] call _send;};
 case "off";case "belt";case "pack";case "outside";case "shuffle";case "loop";case "previous";case "next";case "useBelt": {[_op] call _send;};
 case "aux": {if (_value isEqualType "") then {["aux",_value] call _send;};};
 case "seek": {if (_value isEqualType 0 && {finite _value}) then {["seek",_value] call _send;};};
 case "eq": {if (_value in [0,1,2,3,4]) then {["eq",_value] call _send;};};
 case "volume": {if (_value isEqualType 0 && {finite _value} && {_value >= 0} && {_value <= 100}) then {["volume",_value/100] call _send;};};
 case "close": {closeDialog 0;};
};
if !(_browser getVariable ["ready",false]) exitWith {};
private _native = parseSimpleArray (FIELDLINK_EXTENSION callExtension "music status");
private _error = _display getVariable ["notice",""];
if (_error == "" && {count _native == 3}) then {_error = _native select 2;};
private _playingNames = _object getVariable ["fieldlink_speaker_tracks",[]];
private _vehicle = !(_object isKindOf "fieldlink_speaker_charge6");
private _openVehicle = _vehicle && {(([objNull,_object] call FIELDLINK_FUNC(voice,vehicleProfile)) select 1) in [FIELDLINK_CABIN_OPEN,FIELDLINK_CABIN_OPEN_AIR]};
private _nearby = fieldlink_speaker_objects select {player distance _x <= 200 && {(_x getVariable ["fieldlink_speaker_playing",false]) || {_x == _object}}};
private _listeningSources = _nearby apply {private _owner = _x getVariable ["fieldlink_speaker_source",objNull];[_x getVariable ["fieldlink_speaker_id",0],getText (configOf _x >> "displayName")+" ("+str round (player distance _x)+" m) | "+(if (isNull _owner) then {"No music source"} else {name _owner})]};
private _controller = [_object] call FIELDLINK_FUNC(speaker,controller);
private _canControl = !_listenOnly && {_controller == player} && {player distance _object <= 5 || {vehicle player == _object}};
private _occupants = if (_vehicle) then {(crew _object select {isPlayer _x && {alive _x}}) apply {[netId _x,name _x]}} else {[]};
private _mutedPlayers = (call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_speaker_mutedPlayers",[]];
private _sourceUid = if (isNull _source) then {""} else {getPlayerUID _source};
private _data = [_own,_playlists,_pi,_names,_row,_object getVariable ["fieldlink_speaker_reason","Off"],round (100*(_object getVariable ["fieldlink_speaker_volume",0.5])),_object getVariable ["fieldlink_speaker_eq",0],_vehicle,_openVehicle || {_object getVariable ["fieldlink_speaker_outside",false]},if (isNull _source) then {"None"} else {name _source},_error,getPlayerUID player == FIELDLINK_PHONE_RESERVED_UID && {!((call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_useDefaultTheme",false])},_playingNames param [_object getVariable ["fieldlink_speaker_track",0],"No song playing"],"",_openVehicle,round (100*(_object getVariable ["fieldlink_speaker_personalVolume",1])),_object getVariable ["fieldlink_speaker_personalMute",false],_canControl,true,100,_listeningSources,_object getVariable ["fieldlink_speaker_id",0],_object getVariable ["fieldlink_speaker_playing",false],_object getVariable ["fieldlink_speaker_shuffle",false],_object getVariable ["fieldlink_speaker_loop",false],_object getVariable ["fieldlink_speaker_elapsed",0],_object getVariable ["fieldlink_speaker_duration",0],!_vehicle && {isNull attachedTo _object},if (isNull _controller) then {"Available"} else {name _controller},_occupants,_vehicle && {driver _object == player},_page,_total,getPlayerUID player == FIELDLINK_PHONE_RESERVED_UID,(call FIELDLINK_FUNC(main,storageNamespace)) getVariable ["fieldlink_useDefaultTheme",false],_source == player,_sourceUid != "",(_mutedPlayers findIf {(_x select 0) == _sourceUid}) >= 0,_mutedPlayers];
private _encode = {
 params ["_v"];
 if (_v isEqualType "") exitWith {"String.fromCodePoint(..."+str toArray _v+")"};
 if (_v isEqualType []) exitWith {"["+((_v apply {[_x] call _encode}) joinString ",")+"]"};
 if (_v isEqualType true) exitWith {["false","true"] select _v};
 if (_v isEqualType 0) exitWith {str _v};"null"
};
if (str _data != (_browser getVariable ["state",""])) then {_browser setVariable ["state",str _data];[_browser,["ExecJS","window.Player.update("+([_data] call _encode)+");"]] call fieldlink_speaker_browserAction;};
