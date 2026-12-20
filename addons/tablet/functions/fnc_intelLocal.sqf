#include "\z\fieldlink\addons\main\script_function.hpp"
// Local diary content is never uploaded or granted to additional recipients.
params ["_mode","_payload"];
if (!hasInterface || {isNull player}) exitWith {};
private _subjects = [allDiarySubjects player,localize "STR_A3_BIS_fnc_initIntelObject_intel"] call FIELDLINK_FUNC(tablet,intelSubjects);
private _diary = [];
{_diary append ([player allDiaryRecords _x,_x] call FIELDLINK_FUNC(tablet,intelDiary));} forEach _subjects;
if (_mode == "response") exitWith {
 private _data = _payload;
 if ((_data select 0) == "list") then {
  // Bounded metadata-only diagnostic for runtime diary integration; no intel content.
  private _scan = [_subjects,count _diary];
  if (_scan isNotEqualTo (missionNamespace getVariable ["fieldlink_tablet_intelScan",[]])) then {
   missionNamespace setVariable ["fieldlink_tablet_intelScan",_scan];
   [{format ["Fieldlink Intel Library: matched diary subjects %1; imported records %2",_subjects,count _diary]}] call FIELDLINK_FUNC(main,rptLog);
  };
 };
 if ((_data select 0) == "list") then {_data = [_data,_diary] call FIELDLINK_FUNC(tablet,intelPage);};
 ["intel",_data] call FIELDLINK_FUNC(tablet,web);
};
_payload params ["_kind","_value"];
if (_kind == "diary") exitWith {
 private _i = _diary findIf {(_x select 0) == _value};
 if (_i >= 0) then {private _subject = _diary select _i select 3;closeDialog 0;openMap true;_subject spawn BIS_fnc_selectDiarySubject;};
};
if (_kind == "read" && {_value isEqualType ""} && {_value find "diary:" == 0}) exitWith {
 private _i = _diary findIf {(_x select 0) == _value};
 private _result = ["missing",_value];
 if (_i >= 0) then {private _row = _diary select _i;_result = ["read",_value,_row select 1,_row select 2,false];};
 ["intel",_result] call FIELDLINK_FUNC(tablet,web);
};
["intel",_payload] call FIELDLINK_FUNC(tablet,request);
