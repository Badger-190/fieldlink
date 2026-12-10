#include "..\script_component.hpp"
params ["_unit"];
alive _unit && {isNull objectParent _unit} && {!(_unit getVariable ["ACE_isUnconscious",false])}
