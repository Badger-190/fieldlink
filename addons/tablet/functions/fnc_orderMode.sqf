#include "..\script_component.hpp"
params ["_role","_branch","_permissions"];
if (_role == "Battlefield Commander") exitWith {"commander"};
if (_branch == "Infantry" && {_role == "Platoon Leader"}) exitWith {"platoon"};
if ((_branch == "Infantry" && {_role == "Squad Leader"}) || {"unassigned" in _permissions} || {"squadManager" in _permissions}) exitWith {"squad"};
""
