#include "\z\fieldlink\addons\main\script_function.hpp"
// Only the server may request a local group-leader or fireteam-color change.
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_mode","_unit","_group","_color","_revision"];
if (isNull _unit || {isNull _group} || {!(_mode in ["leader","color"])} || {!(_color in ["MAIN","RED","GREEN","BLUE","YELLOW"])}) exitWith {};
[{
 params ["_mode","_unit","_group","_color","_revision"];
 isNull _unit || {isNull _group} || {group _unit == _group && {_revision < 0 || {(_group getVariable ["fieldlink_tablet_squadRevision",-1]) >= _revision}} && {if (_mode == "leader") then {local _group} else {local _unit}}}
},{
 params ["_mode","_unit","_group","_color","_revision"];
 if (isNull _unit || {isNull _group} || {group _unit != _group}) exitWith {};
 if (_revision >= 0 && {(_group getVariable ["fieldlink_tablet_squadRevision",-1]) != _revision}) exitWith {};
 if (_mode == "leader") then {_group selectLeader _unit;} else {_unit assignTeam _color;};
},_this,5] call CBA_fnc_waitUntilAndExecute;
