#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_mode","tick",[""]],["_value",false]];
if (!hasInterface || {isNull player}) exitWith {false};
private _profile = [player] call FIELDLINK_FUNC(voice,infantryPhoneProfile);
private _vehicle = _profile select 0;
private _eligible = !isNull _vehicle && {(_profile select 1)>=FIELDLINK_CABIN_ARMOR} && {alive player};
private _identity = [player,_vehicle];
if (_identity isNotEqualTo (missionNamespace getVariable ["fieldlink_intercomIdentity",[]])) then {
 fieldlink_intercomIdentity = _identity;fieldlink_intercomConnected = true;fieldlink_intercomAll = false;
};
if (_mode == "toggle") then {fieldlink_intercomConnected = !(missionNamespace getVariable ["fieldlink_intercomConnected",true]);};
if (_mode in ["connect","disconnect"]) then {fieldlink_intercomConnected = _mode == "connect";};
if (_mode == "all") then {fieldlink_intercomAll = _value;};
if (!_eligible || {!isGameFocused} || {call FIELDLINK_FUNC(radios,arsenalActive)} || {!fieldlink_intercomConnected} || {!(([player,1] call FIELDLINK_FUNC(voice,communication)) select 3)}) then {fieldlink_intercomAll = false;};
if (_mode in ["volumeUp","volumeDown"]) then {
 private _v = ((missionNamespace getVariable ["fieldlink_voice_intercomGain",1])+([.1,-.1] select (_mode == "volumeDown"))) max 0 min 2;
 ["fieldlink_voice_intercomGain",_v,0,"client",true] call CBA_settings_fnc_set;
};
if (_eligible && {_mode != "tick" || {diag_tickTime >= (missionNamespace getVariable ["fieldlink_intercomNext",0])}}) then {
 fieldlink_intercomNext = diag_tickTime+.25;
 [player,fieldlink_intercomConnected,fieldlink_intercomAll] remoteExecCall [FIELDLINK_QFUNC(voice,intercomServer),2];
};
if (_mode != "tick") exitWith {true};
["hook"] call FIELDLINK_FUNC(voice,intercomInput);
if (!isNil "ace_interact_menu_fnc_createAction") then {
 if (!(missionNamespace getVariable ["fieldlink_intercomAce",false])) then {
  fieldlink_intercomAce = true;
  {
   _x params ["_mode","_title"];
   private _condition = {
    params ["_target","_player","_mode"];
    alive _player && {objectParent _player isEqualTo _target} && {(([_player] call FIELDLINK_FUNC(voice,infantryPhoneProfile)) select 1)>=FIELDLINK_CABIN_ARMOR} && {
     if (_mode == "disconnect") exitWith {missionNamespace getVariable ["fieldlink_intercomConnected",true]};
     if (_mode == "connect") exitWith {!(missionNamespace getVariable ["fieldlink_intercomConnected",true])};
     true
    }
   };
   private _action = ["fieldlink_intercom_"+_mode,_title,"",{params ["_target","_player","_args"];[_args] call FIELDLINK_FUNC(voice,intercomClient);},_condition,{},_mode,[0,0,0],20,[false,true,false,false,false]] call ace_interact_menu_fnc_createAction;
   {[_x,0,[],_action,true] call ace_interact_menu_fnc_addActionToClass;} forEach ["LandVehicle","Air","Ship"];
  } forEach [["disconnect","Disconnect headset"],["connect","Connect headset"],["volumeUp","Intercom: volume up"],["volumeDown","Intercom: volume down"]];
 };
} else {
 if (!(player getVariable ["fieldlink_intercomActions",false])) then {
  player setVariable ["fieldlink_intercomActions",true];
  {
   _x params ["_mode","_title"];
   player addAction [_title,{params ["","","","_mode"];[_mode] call FIELDLINK_FUNC(voice,intercomClient);},_mode,1.4,false,true,"",format ["(([_this] call fieldlink_fnc_voice_infantryPhoneProfile) select 1)>=2 && {if ('%1' == 'disconnect') exitWith {missionNamespace getVariable ['fieldlink_intercomConnected',true]};if ('%1' == 'connect') exitWith {!(missionNamespace getVariable ['fieldlink_intercomConnected',true])};true}",_mode]];
  } forEach [["disconnect","Disconnect headset"],["connect","Connect headset"],["volumeUp","Intercom: volume up"],["volumeDown","Intercom: volume down"]];
 };
};
