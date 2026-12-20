#include "\z\fieldlink\addons\main\script_function.hpp"
if (!isServer || {!canSuspend}) exitWith {};
{
 private _object = _x;
 if (!isNull _object) then {
  private _rows = +(_object getVariable ["fieldlink_emp_outages",[]]);
  private _hits = _object getVariable ["fieldlink_emp_repairHits",[]];
  private _repaired = (_object getVariable ["fieldlink_emp_damageApplied",false]) && {_hits isNotEqualTo []} && {serverTime-(_object getVariable ["fieldlink_emp_damageAt",serverTime]) > 2} && {(_hits findIf {_object getHitIndex (_x select 0) >= 0.94}) < 0};
  {
   _x params ["_key","_until","_type"];
   if ((_until >= 0 && {serverTime >= _until}) || {_type == "repair" && {_key in ["*","intercom"]} && {_repaired}}) then {[_object,_key] call FIELDLINK_FUNC(emp,recover);};
  } forEach _rows;
 };
 uiSleep 0.001;
} forEach +fieldlink_emp_affected;
private _remaining = fieldlink_emp_affected select {!isNull _x && {(_x getVariable ["fieldlink_emp_outages",[]]) isNotEqualTo []}};
if (_remaining isNotEqualTo fieldlink_emp_affected) then {fieldlink_emp_affected = _remaining;};
if (fieldlink_emp_affected isNotEqualTo (missionNamespace getVariable ["fieldlink_emp_published",[]])) then {
 fieldlink_emp_published = +fieldlink_emp_affected;publicVariable "fieldlink_emp_published";
};
