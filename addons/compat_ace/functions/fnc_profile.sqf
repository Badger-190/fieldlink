#include "..\script_component.hpp"
params [["_save",true,[true]]];
if (!hasInterface || {isNull player}) exitWith {};
if (!(([player,FIELDLINK_VAR(voice,level)] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {};
if (_save) then {
    if (FIELDLINK_VAR(radios,pendingRestore) isNotEqualTo [] || {(([player] call FIELDLINK_FUNC(radios,inventory)) findIf {_x in FIELDLINK_RADIO_BASES}) >= 0}) exitWith {systemChat "Fieldlink: wait for radio assignment/restoration before saving.";};
    profileNamespace setVariable [FIELDLINK_QVAR(radios,savedSettings),[player] call FIELDLINK_FUNC(radios,snapshot)];
    saveProfileNamespace;
    systemChat "Fieldlink: radio settings saved to your local profile.";
} else {
    [player,profileNamespace getVariable [FIELDLINK_QVAR(radios,savedSettings),[]]] call FIELDLINK_FUNC(radios,restore);
};
