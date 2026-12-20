#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_mode",["_name",""],["_data",[]],["_replace",false]];
if (uiNamespace getVariable ["fieldlink_planFileBusy",false]) exitWith {[false,"Another file operation is running."]};
uiNamespace setVariable ["fieldlink_planFileBusy",true];
private _result = [false,"File operation failed."];
if (_mode == "write") then {
 private _text = str toArray str _data;
 private _reply = FIELDLINK_EXTENSION callExtension ((["planfile_begin ","planfile_replace "] select _replace)+_name);
 if (_reply == "OK") then {
  for "_i" from 0 to (count _text-1) step 3000 do {_reply = FIELDLINK_EXTENSION callExtension ("planfile_chunk "+(_text select [_i,3000]));if (_reply != "OK") exitWith {};};
  if (_reply == "OK") then {_reply = FIELDLINK_EXTENSION callExtension "planfile_commit";};
 };
 _result = [_reply == "OK",_reply];
} else {
 private _reply = FIELDLINK_EXTENSION callExtension (if (_mode == "list") then {"planfile_list"} else {"planfile_open "+_name});
 private _size = parseNumber _reply;
 if (_size > 0 && {_size <= 8388608}) then {
  private _text = "";
  for "_i" from 0 to (_size-1) step 3000 do {_text = _text+(FIELDLINK_EXTENSION callExtension format ["planfile_read %1",_i]);};
  private _value = parseSimpleArray _text;
  if (_mode == "list") then {_result = [true,_value];} else {
   if (_value isEqualType [] && {_value isEqualTypeAll 0} && {(_value findIf {_x < 0 || {_x > 1114111} || {_x != floor _x}}) < 0}) then {_result = [true,parseSimpleArray toString _value];};
  };
 } else {_result = [false,_reply];};
};
uiNamespace setVariable ["fieldlink_planFileBusy",false];
[{format ["Fieldlink Op Board file: action=%1 success=%2",_mode,_result select 0]}] call FIELDLINK_FUNC(main,rptLog);
_result
