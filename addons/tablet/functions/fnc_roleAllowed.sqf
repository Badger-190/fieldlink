#include "..\script_component.hpp"
params ["_role","_branch","_occupied"];
if (!(_role in ([_branch] call fieldlink_fnc_tablet_branchRoles))) exitWith {"Role is not available in this branch."};
if (_occupied) exitWith {"No available slot for this role on your side."};
""
