#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_obj"];
if (isNil {_obj getVariable "fieldlink_hacking_localLabelId"}) then {
 fieldlink_hacking_localLabelNext = (missionNamespace getVariable ["fieldlink_hacking_localLabelNext",0])+1;
 _obj setVariable ["fieldlink_hacking_localLabelId",fieldlink_hacking_localLabelNext];
};
private _type = switch (_obj getVariable ["fieldlink_hacking_kind",""]) do {case "tower": {"Tower"};case "intel": {"Intel item"};default {"Jammer"};};
format ["%1 %2",_type,_obj getVariable "fieldlink_hacking_localLabelId"]
