#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-owned bounded mission history; token prevents duplicate missed entries.
params ["_recipient","_call"];
if (isNull _recipient || {getPlayerUID _recipient == ""} || {(_call select 0) != "ring"}) exitWith {};
private _uid = getPlayerUID _recipient;
private _rows = FIELDLINK_VAR(phone,missed) getOrDefault [_uid,[]];
if ((_rows findIf {(_x select 0) == (_call select 3)}) >= 0) exitWith {};
_rows insert [0,[[_call select 3,_call select 4,_call select 5,FIELDLINK_VAR(phone,numbers) getOrDefault [_call select 4,"-----"],serverTime]]];
if (count _rows > 20) then {_rows resize 20;};
FIELDLINK_VAR(phone,missed) set [_uid,_rows];
