#include "\z\fieldlink\addons\main\script_function.hpp"
if (!hasInterface || {isNull player}) exitWith {};
if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) exitWith {};
if (!(player getVariable [FIELDLINK_QVAR(radios,boosterActionAdded),false])) then {
    player setVariable [FIELDLINK_QVAR(radios,boosterActionAdded),true];
    player addAction ["Deploy booster antenna",{["deploy"] call FIELDLINK_FUNC(radios,boosterRequest);},nil,1.5,false,true,"",FIELDLINK_STRINGIFY([_this] call FIELDLINK_FUNC(radios,boosterAvailable))];
};
{
    if (!isNull _x && {!(_x getVariable [FIELDLINK_QVAR(radios,boosterActionAdded),false])}) then {
        _x setVariable [FIELDLINK_QVAR(radios,boosterActionAdded),true];
        _x addAction ["Collapse booster antenna",{params ["_target"];["collapse",_target] call FIELDLINK_FUNC(radios,boosterRequest);},nil,1.5,false,true,"",format ["[_this,_target] call %1",FIELDLINK_QFUNC(radios,boosterAvailable)],3];
    };
} forEach (missionNamespace getVariable [FIELDLINK_QVAR(radios,boosters),[]]);
