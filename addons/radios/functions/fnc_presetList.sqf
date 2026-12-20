#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit"];
private _side = [sideUnknown,west,east,independent,civilian] find (side group _unit);
private _rows = [];
{
 private _r = fieldlink_radios_presets get _x;
 if ((_r select 3) in [0,_side]) then {_rows pushBack [_x,_r select 0,_r select 1,_r select 2,_r select 4,_r select 5,_r param [6,-1],_r param [7,"0000"],_r param [8,false]];};
} forEach keys (missionNamespace getVariable ["fieldlink_radios_presets",createHashMap]);
_rows = [_rows,[],{parseNumber (_x select 0)},"ASCEND"] call BIS_fnc_sortBy;
{
 _x params ["_id","_r"];
 _rows pushBack [_id,_r select 0,_r select 1,_r select 2,_r select 4,_r select 5,_r param [6,-1],_r param [7,"0000"],_r param [8,false]];
} forEach (_unit getVariable ["fieldlink_radios_missionPresets",[]]);
_rows
