#include "..\script_component.hpp"
// Returns the next state or empty string for a rejected transition.
params ["_state","_action","_author","_provider","_artillery",["_atCommand",false],["_busy",false]];
if (_state in ["Completed","Cancelled"]) exitWith {""};
if (_author && {_action == "cancel"}) exitWith {"Cancelled"};
if (_author && {_action == "end"} && {_artillery} && {_state != "Pending"}) exitWith {"Completed"};
if (_provider && {_action == "unable"} && {_state != "Unable"}) exitWith {"Unable"};
if (_provider && {_action == "accept"} && {_state == "Pending"} && {!_busy}) exitWith {if (_artillery && {_atCommand}) then {"Awaiting Fire Command"} else {"Accepted"}};
if (_author && {_action == "fire"} && {_artillery} && {_state == "Awaiting Fire Command"}) exitWith {"Accepted"};
if (_provider && {_action == "complete"} && {!_artillery} && {_state in ["Accepted","En route","On station"]}) exitWith {"Completed"};
""
