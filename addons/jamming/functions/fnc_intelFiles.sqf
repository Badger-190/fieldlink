#include "\z\fieldlink\addons\main\script_function.hpp"
// Eden can enumerate files. Its saved catalogue also supplies the multiplayer Zeus picker.
private _files = +(missionNamespace getVariable ["fieldlink_hacking_audioFiles",[]]);
{_files append addonFiles ["$mission",_x];} forEach [".ogg",".wav",".wss"];
_files append getArray (missionConfigFile >> "FieldlinkIntelAudioFiles");
{
 private _sound = getArray (_x >> "sound");
 if (_sound isNotEqualTo [] && {(_sound select 0) isEqualType ""}) then {_files pushBack (_sound select 0);};
} forEach ("true" configClasses (missionConfigFile >> "CfgSounds"));
_files = _files apply {
 private _path = _x;
 if (_path isEqualType "") then {
  private _root = getMissionPath "";
  if (_root != "" && {_path find _root == 0}) then {_path = _path select [count _root];};
  if (toLower (_path select [0,9]) in ["$mission\","$mission/"]) then {_path = _path select [9];};
 };
 _path
};
_files = _files select {[_x] call fieldlink_fnc_jamming_intelFileValid};
_files = _files arrayIntersect _files;_files sort true;_files
