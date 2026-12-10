#include "..\script_component.hpp"
if (!hasInterface || {isNull player} || {!alive player} || {!("fieldlink_tablet" in items player)} || {dialog}) exitWith {false};
createDialog "fieldlink_tablet_dialog";
true
