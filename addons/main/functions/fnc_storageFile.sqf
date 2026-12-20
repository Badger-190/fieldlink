#include "\z\fieldlink\addons\main\script_function.hpp"
// File transport is ASCII codepoint arrays, avoiding UTF-8 chunk boundaries.
params ["_mode",["_name","settings"],["_value",[]]];
if (uiNamespace getVariable ["fieldlink_storage_busy",false]) exitWith {if (_mode == "write") then {systemChat "Fieldlink: another save is in progress; retry.";false} else {["error",[]]}};
uiNamespace setVariable ["fieldlink_storage_busy",true];
if (_mode == "write") exitWith {
 private _payload = str (toArray (str _value));
 private _result = FIELDLINK_EXTENSION callExtension ("save_begin "+_name);
 if (_result == "OK") then {
  for "_offset" from 0 to ((count _payload)-1) step 3000 do {
   _result = FIELDLINK_EXTENSION callExtension ("save_chunk "+(_payload select [_offset,3000]));
   if (_result != "OK") exitWith {};
  };
  if (_result == "OK") then {_result = FIELDLINK_EXTENSION callExtension "save_commit";};
 };
 if (_result != "OK") then {systemChat ("Fieldlink save failed: "+_result);};
 uiNamespace setVariable ["fieldlink_storage_busy",false];
 _result == "OK"
};
private _result = FIELDLINK_EXTENSION callExtension ("save_open "+_name);
if (_result == "MISSING") exitWith {uiNamespace setVariable ["fieldlink_storage_busy",false];["missing",[]]};
private _size = parseNumber _result;
if (_size <= 0 || {_size > 1048576}) exitWith {uiNamespace setVariable ["fieldlink_storage_busy",false];["error",[]]};
private _payload = "";
for "_offset" from 0 to (_size-1) step 3000 do {_payload = _payload + (FIELDLINK_EXTENSION callExtension format ["save_read %1",_offset]);};
private _chars = parseSimpleArray _payload;
if !(_chars isEqualType [] && {_chars isEqualTypeAll 0}) exitWith {uiNamespace setVariable ["fieldlink_storage_busy",false];["error",[]]};
uiNamespace setVariable ["fieldlink_storage_busy",false];
["ok",parseSimpleArray (toString _chars)]
