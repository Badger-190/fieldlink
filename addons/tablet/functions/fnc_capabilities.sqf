#include "\z\fieldlink\addons\main\script_function.hpp"
// _assignment comes only from a server-validated applied roster, never a profile.
params ["_role","_branch",["_assignment",[]],["_expanded",false]];
private _permissions = ["home","bft","settings","messages","mysquad","intel","uav","cameras","alerts","orders","orbat","opboard"];
private _view = "Infantryman";
if (_role in ["Battlefield Commander","Platoon Leader","Squad Leader","Vehicle Commander","Squadron Commander","Flight Commander"]) then {_permissions pushBack "command";};
if (_role == "Battlefield Commander" || {_branch == "Infantry" && {_role in ["Platoon Leader","Squad Leader"]}}) then {
 _view = _role; _permissions pushBack "squad";
} else {
 if (_assignment isEqualTo []) then {
  if (_expanded) then {_view = "Squad Leader";};
 } else {
  _assignment params ["_leaderRole","_medic","_rto","_teamLead"];
  if (_leaderRole in ["Battlefield Commander","Platoon Leader"]) then {_view = _leaderRole; _permissions pushBack "headquarters";};
  private _duty = _assignment param [4,""]; if (_duty in ["logistics","artillery"]) then {_permissions pushBackUnique _duty;};
  if (_medic) then {_permissions pushBack "medic";};
  if (_rto) then {_permissions pushBack "rto";};
  if (_teamLead && {_leaderRole == "Squad Leader"}) then {_permissions pushBack "fireteam";};
 };
};
// Expanded access is a server policy for players without an applied assignment.
// It never changes the login role or grants Commander identity/marker authority.
if (_expanded && {_assignment isEqualTo []}) then {
 { _permissions pushBackUnique _x; } forEach ["squad","medic","rto","fireteam","unassigned","logistics","artillery"];
 if (_view == "Infantryman") then {_view = "Squad Leader";};
};
[_view,_permissions]
