#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_d"];
private _data = uiNamespace getVariable ["fieldlink_hacking_intelEdit",[]];
if (count _data != 5) exitWith {_d closeDisplay 2;};
_d setVariable ["target",_data select 0];
private _make = {
 params ["_class","_id","_text","_x","_y","_w","_h"];
 private _c = _d ctrlCreate [_class,_id];_c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlSetText _text;_c ctrlCommit 0;_c
};
private _bg = ["RscText",-1,"",0.2,0.12,0.6,0.77] call _make;_bg ctrlSetBackgroundColor [0.06,0.07,0.05,0.98];
["RscText",-1,"FIELDLINK / COMMUNICATION INTEL",0.22,0.14,0.55,0.05] call _make;
["RscText",-1,"Title",0.22,0.21,0.12,0.04] call _make;
["fieldlink_jamming_edit",15801,_data select 1,0.34,0.21,0.42,0.05] call _make;
["RscText",-1,"Contents (use <br/> for paragraphs)",0.22,0.27,0.54,0.04] call _make;
["fieldlink_intel_contents",15802,_data select 2,0.22,0.32,0.54,0.18] call _make;
["RscText",-1,"Mission audio",0.22,0.51,0.54,0.04] call _make;
private _picker = ["RscCombo",15803,"",0.22,0.56,0.54,0.04] call _make;
private _path = ["fieldlink_jamming_edit",15804,_data select 3,0.22,0.61,0.54,0.04] call _make;
_path ctrlSetTooltip "Mission-relative audio path. Leave empty for text only.";
_path ctrlAddEventHandler ["KeyDown",{(ctrlParent (_this select 0)) setVariable ["recorded",false];false}];
_picker lbAdd "None (text only)";_picker lbSetData [0,""];
private _files = (_data select 4)+(call fieldlink_fnc_jamming_intelFiles);
_files = _files arrayIntersect _files;_files sort true;
if ((_data select 3) == "@keep") then {private _i = _picker lbAdd "Keep existing Zeus recording";_picker lbSetData [_i,"@keep"];};
{private _i = _picker lbAdd _x;_picker lbSetData [_i,_x];} forEach _files;
for "_i" from 0 to (lbSize _picker-1) do {if ((_picker lbData _i) == (_data select 3)) then {_picker lbSetCurSel _i;};};
_picker ctrlAddEventHandler ["LBSelChanged",{
 params ["_c","_i"];private _d = ctrlParent _c;
 (_d displayCtrl 15804) ctrlSetText (_c lbData _i);_d setVariable ["recorded",false];
}];
private _record = ["fieldlink_jamming_button",15806,"RECORD TRANSMISSION",0.22,0.67,0.54,0.05] call _make;
_record ctrlAddEventHandler ["ButtonClick",{["record"] call fieldlink_fnc_jamming_intelAudio;}];
["RscText",15805,"Record up to 30 seconds using your Fieldlink microphone.",0.22,0.73,0.54,0.04] call _make;
private _save = ["fieldlink_jamming_button",15810,"SAVE INTEL",0.22,0.80,0.26,0.06] call _make;
_save ctrlAddEventHandler ["ButtonClick",{[ctrlParent (_this select 0)] call fieldlink_fnc_jamming_intelSave;}];
private _cancel = ["fieldlink_jamming_button",-1,"CANCEL",0.50,0.80,0.26,0.06] call _make;
_cancel ctrlAddEventHandler ["ButtonClick",{(ctrlParent (_this select 0)) closeDisplay 2;}];
