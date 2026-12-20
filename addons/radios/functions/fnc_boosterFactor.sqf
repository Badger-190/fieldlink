#include "\z\fieldlink\addons\main\script_function.hpp"
// Server-owned list and live positions prevent stacking and preserve coverage during overlap handoffs.
params ["_unit"];
if (!isServer || {isNull _unit} || {!alive _unit}) exitWith {1};
private _boosters = missionNamespace getVariable [FIELDLINK_QVAR(radios,boosters),[]];
if ((_boosters findIf {!isNull _x && {alive _x} && {!([_x] call FIELDLINK_FUNC(main,empDisabled))} && {!isObjectHidden _x} && {_unit distance _x <= FIELDLINK_BOOSTER_RADIUS}}) >= 0) exitWith {FIELDLINK_BOOSTER_MULTIPLIER};
1
