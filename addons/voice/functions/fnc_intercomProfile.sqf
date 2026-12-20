#include "\z\fieldlink\addons\main\script_function.hpp"
// [network (0 crew, 1 passengers), connected, all-call, gain, external phone].
params [["_unit",objNull,[objNull]]];
private _profile = [_unit] call FIELDLINK_FUNC(voice,infantryPhoneProfile);
_profile params ["_vehicle","_cabin"];
if (isNull _vehicle || {_cabin < FIELDLINK_CABIN_ARMOR}) exitWith {[0,false,false,1,false]};
if ([_vehicle,"intercom",false] call FIELDLINK_FUNC(main,empDisabled)) exitWith {[0,false,false,1,false]};
private _phone = isNull objectParent _unit;
private _group = 0;
if (!_phone) then {
 private _seat = (fullCrew _vehicle) select {(_x select 0) isEqualTo _unit};
 if (_seat isNotEqualTo []) then {
  private _row = _seat select 0;
  _group = parseNumber (toLower (_row select 1) == "cargo" || {_row param [4,false]});
 };
};
private _r = _unit getVariable ["fieldlink_intercomReport",[]];
private _connected = true;private _all = false;
if (count _r == 5 && {(_r select 0) isEqualTo _vehicle} && {(_r select 4) == owner _unit}) then {
 _connected = _r select 1;
 _all = _connected && {_r select 2} && {serverTime-(_r select 3)<0.75};
};
[_group,_connected,_all,1,_phone]
