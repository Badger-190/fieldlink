#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-local only. Initialize once; later tablet edits always win.
params ["_logic","_data"];
if (!isServer || {isRemoteExecuted} || {isNull _logic}) exitWith {[false,"server-local initialization required"]};
if (_logic getVariable ["fieldlink_orbatApplied",false]) exitWith {[true,"already initialized; runtime edits preserved"]};
if (!([_data] call FIELDLINK_FUNC(tablet,orbatValidate))) exitWith {[false,"invalid company configuration"]};
_data params ["_version","_company","_side","_platoons"];
private _existing = fieldlink_tablet_orbatMission;
private _refs = [];
{if ((_x select 4) != "") then {_refs pushBack (_x select 4);};{_refs pushBack (_x select 3);} forEach (_x select 5);} forEach _platoons;
private _bad = _refs findIf {
 private _ref = _x;private _g = missionNamespace getVariable [_ref,grpNull];
 !(_g isEqualType grpNull) || {!isNull _g && {str side _g != _side}} || {(_existing findIf {toLower (_x select 6) == toLower _ref}) >= 0}
};
if (_bad >= 0) exitWith {[false,format ["group %1 has the wrong side/type or is already assigned by another manager",_refs select _bad]]};
private _companies = +(fieldlink_tablet_companies getOrDefault [_side,[]]);
if (count _companies >= 32) exitWith {[false,"company limit reached"]};
fieldlink_tablet_orbatNext = fieldlink_tablet_orbatNext+1;
private _prefix = format ["eden:%1:",fieldlink_tablet_orbatNext];private _parents = [];
{
 _x params ["_id","_name","_type","_branch","_hq","_squads"];
 private _pid = _prefix+_id;_parents pushBack _pid;private _links = [];
 fieldlink_tablet_orbatMission pushBack [_pid,_side,"platoon",_name,_type,_branch,_hq];
 {
  _x params ["_id","_name","_type","_group"];
  private _sid = _prefix+_id;_links pushBack _sid;
  fieldlink_tablet_orbatMission pushBack [_sid,_side,"squad",_name,_type,_branch,_group];
 } forEach _squads;
 fieldlink_tablet_commandPlatoons set [_side+":"+_pid,_links];
 fieldlink_tablet_orbatNames set [_side+":"+_pid,[_name,_type]];
} forEach _platoons;
_companies pushBack [_prefix+"company",_company,_parents];
fieldlink_tablet_companies set [_side,_companies];
_logic setVariable ["fieldlink_orbatApplied",true];
fieldlink_tablet_orbatRevision = fieldlink_tablet_orbatRevision+1;
private _missing = _refs select {isNull (missionNamespace getVariable [_x,grpNull])};
[true,format ["initialized %1 with %2 platoons; unavailable groups: %3",_company,count _parents,_missing]]
