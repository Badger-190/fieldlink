#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_unit","_action","_payload"];
if (!isServer || {!isRemoteExecuted} || {remoteExecutedOwner != owner _unit}) exitWith {};
private _uid = getPlayerUID _unit; private _side = side group _unit; private _key = str _side;
private _s = fieldlink_tablet_sessions getOrDefault [_uid,[]];
if ((_s param [0,objNull]) != _unit || {(_s param [1,sideUnknown]) != _side}) exitWith {};
private _reply = { ["orbatState",[_unit] call FIELDLINK_FUNC(tablet,orbatData)] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit]; };
if (_action == "orbatSync") exitWith {call _reply;};
private _error = {params ["_text"]; ["error",_text] remoteExecCall ["fieldlink_fnc_tablet_response",owner _unit]; call _reply;};
if (count _payload != 6) exitWith {};
_payload params ["_mode","_id","_name","_type","_links","_revision"];
if (!(_mode isEqualType "") || {!(_id isEqualType "")} || {!(_name isEqualType "")} || {!(_type isEqualType "")} || {!(_links isEqualType [])} || {!(_links isEqualTypeAll "")} || {count _links > 64} || {count _name > 80} || {count _type > 40} || {!(_revision isEqualType 0)}) exitWith {};
if (_revision != fieldlink_tablet_orbatRevision) exitWith {["The roster changed. Review the refreshed OrBat before saving again."] call _error;};
private _bfc = (_s select 2) == "Battlefield Commander";
private _data = [_unit] call FIELDLINK_FUNC(tablet,orbatData); private _platoons = _data select 4; private _squads = _data select 5;
private _ok = false;
if (_mode == "platoon") then {
 private _p = _platoons select {(_x select 0) == _id};
 if (_p isNotEqualTo [] && {_bfc || {((_p select 0) param [6,_id]) == _uid && {(_s select 2) in ["Platoon Leader","Squadron Commander"]} && {(_s select 3) == (_p select 0 select 3)}}} && {_name != ""} && {_type != ""}) then {
  private _branch = _p select 0 select 3;
  private _valid = (_links findIf {private _id = _x; (_squads findIf {(_x select 0) == _id && {(_x select 3) == _branch}}) < 0}) < 0;
  private _conflict = (_platoons findIf {(_x select 0) != _id && {((_x select 4) arrayIntersect _links) isNotEqualTo []}}) >= 0;
  if (_valid && {_bfc || {!_conflict}}) then {
   // Materialize all affected parents so native armor/air links cannot reappear.
   {if ((_x select 0) != _id && {((_x select 4) arrayIntersect _links) isNotEqualTo []}) then {fieldlink_tablet_commandPlatoons set [_key+":"+(_x select 0),(_x select 4)-_links];};} forEach _platoons;
   fieldlink_tablet_commandPlatoons set [_key+":"+_id,_links arrayIntersect _links];
   fieldlink_tablet_orbatNames set [_key+":"+_id,[_name,_type]]; _ok = true;
  };
 };
};
if (_mode in ["company","deleteCompany"] && {_bfc}) then {
 private _companies = +(fieldlink_tablet_companies getOrDefault [_key,[]]);
 private _at = _companies findIf {(_x select 0) == _id};
 if (_mode == "deleteCompany") then {if (_at >= 0) then {_companies deleteAt _at; _ok = true;};} else {
  if (_name != "" && {(_links findIf {private _id = _x; (_platoons findIf {(_x select 0) == _id}) < 0}) < 0} && {_id == "" || {_at >= 0}} && {count _companies < 32 || {_at >= 0}}) then {
   if (_id == "") then {_id = format ["company:%1",fieldlink_tablet_orbatRevision];};
   { _x set [2,(_x select 2)-_links]; } forEach _companies;
   private _row = [_id,_name,_links arrayIntersect _links];
   if (_at < 0) then {_companies pushBack _row;} else {_companies set [_at,_row];}; _ok = true;
  };
 };
 if (_ok) then {fieldlink_tablet_companies set [_key,_companies];};
};
if (!_ok) exitWith {["Assignment not allowed. Platoon leaders manage their own unassigned squads; only BFC can reassign squads or manage companies."] call _error;};
fieldlink_tablet_orbatRevision = fieldlink_tablet_orbatRevision+1;
call _reply;
