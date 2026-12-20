#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_side","_uids","_sender","_title","_id",["_pos",[]],["_approval",""]];
fieldlink_tablet_alertId = fieldlink_tablet_alertId+1;
{private _key = str _side+":"+_x; private _box = fieldlink_tablet_alertBoxes getOrDefault [_key,[]];
 _box pushBack [fieldlink_tablet_alertId,2,serverTime,_sender,"Support",[],_pos,(["SPECIALTY","SUPPORT"] select (_approval == "")),false,[_id,_title,_approval]];
 if (count _box > 100) then {_box deleteAt 0;}; fieldlink_tablet_alertBoxes set [_key,_box];
} forEach (_uids arrayIntersect _uids);
