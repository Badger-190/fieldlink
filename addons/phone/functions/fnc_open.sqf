#include "..\script_component.hpp"
if (isNull player || {!alive player} || {dialog} || {!(FIELDLINK_PHONE_ITEM in items player)}) exitWith {false};
if (!(([player] call FIELDLINK_FUNC(voice,communication)) select 3)) exitWith {false};
FIELDLINK_VAR(phone,page) = "home";
createDialog FIELDLINK_QVAR(phone,dialog);
true
