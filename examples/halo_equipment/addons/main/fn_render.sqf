// Presentation only. Read the live state already owned by Fieldlink.
disableSerialization;
params ["_d"];
private _s=_d getVariable ["fieldlink_short_range_state",[]];
if (count _s < 10) exitWith {};
private _slot=_d getVariable ["fieldlink_short_range_slot",0];
private _ink=_d getVariable ["ib_halo_accent","#aee36e"];
private _pri=[_s select 0] call fieldlink_fnc_radios_formatChannel;
private _add=[_s select 1] call fieldlink_fnc_radios_formatChannel;
private _code=["CLEAR","PROTECTED"] select (_s select ([2,4] select _slot));
(_d displayCtrl 88101) ctrlSetStructuredText parseText format ["<t font='RobotoCondensedBold' color='%1' size='1.1'>%2 PRI  %3 MHz<br/>%4 ADD  %5 MHz</t><br/><t font='RobotoCondensed' color='#a9bdbd' size='.8'>%6   /   VOL %7   /   %8 INPUT</t>",_ink,[">",""] select (_slot!=0),_pri,[">",""] select (_slot!=1),_add,_code,_s select 6,["FREQ","CODE"] select (_d getVariable ["fieldlink_short_range_codeMode",false])];
(_d displayCtrl 88102) ctrlSetText ("EAR / "+(["BOTH","LEFT","RIGHT"] select (_s select (7+_slot))));
(_d displayCtrl 88103) ctrlSetText (["HEADSET","SPEAKER"] select (_s select 9));
