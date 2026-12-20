#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_sample"];
if (!(_sample isEqualType []) || {count _sample != 9}) exitWith {false};
if (!((_sample select [0,7]) isEqualTypeAll "")) exitWith {false};
if (!((_sample select 0) in ["ACE","Vanilla","KAT","ACM"]) || {!((_sample select 1) in ["green","yellow","red","black"])} || {((_sample select [0,7]) findIf {count _x > 80}) >= 0} || {!((_sample select 7) isEqualType true)}) exitWith {false};
private _parts = _sample select 8;
if (!(_parts isEqualType []) || {count _parts > 24}) exitWith {false};
(_parts findIf {
 !(_x isEqualType []) || {count _x != 2} || {!((_x select 0) isEqualType "")} || {count (_x select 0) > 64} || {!((_x select 1) isEqualType [])} || {count (_x select 1) > 24} || {((_x select 1) findIf {!(_x isEqualType "") || {count _x > 160}}) >= 0}
}) < 0
