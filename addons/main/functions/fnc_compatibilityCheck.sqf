#include "..\script_component.hpp"
// CfgFunctions preStart runs after addons load, before the main menu or missions.
private _identities = [];
{
    { _identities pushBack configName _x; } forEach ("true" configClasses (configFile >> _x));
} forEach ["CfgPatches","CfgFunctions"];
{
    _identities pushBack configName _x;
    _identities pushBack getText (_x >> "name");
    _identities pushBack getText (_x >> "dir");
} forEach ("true" configClasses (configFile >> "CfgMods"));
if (isClass (configFile >> "cTab_settings")) then {_identities pushBack "cTab_settings";};
private _match = [_identities] call (uiNamespace getVariable "fieldlink_fnc_main_compatibilityMatch");
uiNamespace setVariable ["fieldlink_main_incompatibilities",_match arrayIntersect _match];
uiNamespace setVariable ["fieldlink_main_incompatible",_match isNotEqualTo []];
