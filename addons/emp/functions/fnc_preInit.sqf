#include "\z\fieldlink\addons\main\script_function.hpp"
["fieldlink_emp_mode","LIST",["EMP mode","Arcade: temporary outages. Realism: repairable vehicles and configurable equipment recovery."],["Fieldlink EMP","Behavior"],[[0,1],["Arcade","Realism"],1],1] call CBA_fnc_addSetting;
{
 _x params ["_key","_label","_default"];
 ["fieldlink_emp_resistance_"+_key,"SLIDER",[_label+" resistance","Default protection, 0 to 100. 100 is immune. Class and object overrides take precedence."],["Fieldlink EMP","Resistance"],[0,100,_default,0],1] call CBA_fnc_addSetting;
} forEach [["car","Cars",10],["armor","Armored vehicles",40],["helicopter","Helicopters",20],["plane","Planes",25],["artillery","Artillery",30],["ship","Boats / ships",15],["uav","UAVs / UGVs",10],["static","Static weapons",10],["land","Other land vehicles",10],["air","Other aircraft",20],["equipment","Electronic equipment",0]];
{
 _x params ["_key","_label","_tip","_min","_max","_default"];
 ["fieldlink_emp_"+_key,"SLIDER",[_label,_tip],["Fieldlink EMP","Behavior"],[_min,_max,_default,0],1] call CBA_fnc_addSetting;
} forEach [["arcadeTime","Arcade recovery (seconds)","Zero means no automatic recovery.",0,3600,120],["equipmentTime","Realism equipment recovery (seconds)","Class or object config overrides this default. Zero means never automatically recover.",0,3600,300],["failureThreshold","Equipment failure threshold","Minimum pulse strength after distance and resistance to cause an outage.",1,100,10],["intercomThreshold","Intercom failure threshold","Intercom uses its own resistance. Default resistance is vehicle resistance plus 20.",1,100,30]];
["fieldlink_emp_effectVolume","SLIDER",["EMP effect volume","Local EMP sound level; does not change voice or music settings."],["Fieldlink EMP","Client effects"],[0,1,0.5,2],0] call CBA_fnc_addSetting;
["fieldlink_emp_visualEffects","CHECKBOX",["EMP screen effects","Brief local flash. Does not change equipment outages."],["Fieldlink EMP","Client effects"],true,0] call CBA_fnc_addSetting;
