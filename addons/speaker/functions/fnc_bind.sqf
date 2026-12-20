#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_object"];
if (_object getVariable ["fieldlink_speaker_bound",false]) exitWith {};
_object setVariable ["fieldlink_speaker_bound",true];
_object addAction ["Turn on / control BBB speaker",{params ["_target"];["open",_target] call FIELDLINK_FUNC(speaker,ui);},nil,1.5,true,true,"","alive _this",5];
