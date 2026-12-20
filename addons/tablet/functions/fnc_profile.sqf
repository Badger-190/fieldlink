#include "\z\fieldlink\addons\main\script_function.hpp"
params [["_value",[]]];
// Validate the entire user profile before it reaches controls or role requests.
if !(_value isEqualType [] && {count _value in [3,5]}) exitWith {[]};
_value params ["_version","_role","_prefs"];
if ((_version == 2 && {count _value != 5}) || {!(_version in [1,2])} || {!(_role isEqualType "")}) exitWith {[]};
private _branch = _value param [3,if (_role == "Crewman") then {"Armor"} else {(["Infantry","Air"] select (_role == "Pilot"))}];
private _permissions = _value param [4,[]];
if (_version == 1) then {
 if (_role in ["RTO","Medic"]) then {_permissions = [toLower _role];};
 if (_role in ["Infantry","RTO","Medic","Zeus"]) then {_role = "Infantryman";};
};
if (!(_branch isEqualType "") || {!(_role in ([_branch] call fieldlink_fnc_tablet_branchRoles))} || {!(_permissions isEqualType [])} || {count _permissions > 40} || {(_permissions findIf {!(_x in ["home","bft","settings","messages","orbat","opboard","command","flight","squadron","myflight","engineer","teamservices","crew","platoon","mycrew","mysquad","intel","uav","cameras","alerts","orders","support","jtac","fo","logistics","artillery","squad","headquarters","medic","rto","fireteam","unassigned","squadManager"])}) >= 0}) exitWith {[]};
if !(_prefs isEqualType [] && {count _prefs in [6,7,8,9,10,11]}) exitWith {[]};
private _keys = _prefs select 0;
if !(_keys isEqualType [] && {count _keys == 6} && {_keys isEqualTypeAll ""} && {(_keys findIf {!(_x in ["home","bft","settings","messages","orbat","opboard","command","flight","squadron","myflight","engineer","teamservices","crew","platoon","mycrew","squad","mysquad","intel","uav","cameras","medic","alerts","orders","support","jtac","fo"])}) < 0}) exitWith {[]};
if !((_prefs select [1,5]) isEqualTypeAll true) exitWith {[]};
private _digits = _prefs param [6,6];
if (!(_digits in [6,8,10])) exitWith {[]};
private _audio = _prefs param [7,[0,0]];
if !(_audio isEqualType [] && {count _audio == 2} && {(_audio select 0) in [0,1,2,3]} && {(_audio select 1) in [0,1,2,3,4,5,6,7,8,9]}) exitWith {[]};
private _volumes = _prefs param [8,[5,5]];
if !(_volumes isEqualType [] && {count _volumes == 2} && {(_volumes findIf {!(_x in [0,1,2,3,4,5])}) < 0}) exitWith {[]};
private _mascal = _prefs param [9,[0,5]];
if !(_mascal isEqualType [] && {count _mascal == 2} && {(_mascal select 0) in [0,1,2,3,4,5,6,7,8,9]} && {(_mascal select 1) in [0,1,2,3,4,5]}) exitWith {[]};
private _command = _prefs param [10,[1,5]];
if !(_command isEqualType [] && {count _command == 2} && {(_command select 0) in [0,1,2,3,4,5,6,7,8,9]} && {(_command select 1) in [0,1,2,3,4,5]}) exitWith {[]};
[2,_role,[+_keys]+(_prefs select [1,5])+[_digits,+_audio,+_volumes,+_mascal,+_command],_branch,+_permissions]
