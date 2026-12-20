#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_path",""]];
if (!(_path isEqualType "") || {count _path <= 4} || {count _path > 240}) exitWith {false};
private _ext = toLower (_path select [(count _path-4) max 0]);
count _path > 4 && {count _path <= 240} && {_ext in [".ogg",".wav",".wss"]} &&
{!((_path select [0,1]) in ["/","\"])} && {!(".." in _path)} &&
{(toArray _path) findIf {_x < 32 || {_x in [34,39,58,60,62,124]}} < 0}
