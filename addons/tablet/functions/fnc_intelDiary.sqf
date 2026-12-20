#include "\z\fieldlink\addons\main\script_function.hpp"
// Each source subject has its own ID namespace, including overlapping record IDs.
params ["_diary",["_subject",""]];
private _rows = [];
{
 if (_x isEqualType [] && {count _x >= 3} && {(_x select 0) isEqualType 0 || {(_x select 0) isEqualType ""}} && {(_x select 1) isEqualType ""} && {(_x select 2) isEqualType ""}) then {
  private _id = "diary:"+(if (_subject == "") then {""} else {str toArray _subject+":"})+str (_x select 0);
  _rows pushBack [_id,_x select 1,_x select 2,_subject];
 };
} forEach _diary;
_rows
