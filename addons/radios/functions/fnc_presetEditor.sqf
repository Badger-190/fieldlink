#include "\z\fieldlink\addons\main\script_function.hpp"
disableSerialization;
params ["_mode","_d"];
if (_mode == "load") then {
 private _make = {
  params ["_class","_id","_text","_x","_y","_w","_h"];
  private _c = _d ctrlCreate [_class,_id];_c ctrlSetPosition [safeZoneX+safeZoneW*_x,safeZoneY+safeZoneH*_y,safeZoneW*_w,safeZoneH*_h];_c ctrlSetText _text;_c ctrlCommit 0;_c
 };
 private _bg = ["RscText",-1,"",.16,.12,.68,.76] call _make;_bg ctrlSetBackgroundColor [.06,.07,.05,1];
 ["RscText",-1,"FIELDLINK / MISSION RADIO PRESETS",.18,.14,.64,.05] call _make;
 private _list = ["RscListbox",17701,"",.18,.21,.28,.47] call _make;
 _list ctrlAddEventHandler ["LBSelChanged",{["select",ctrlParent (_this select 0)] call FIELDLINK_FUNC(radios,presetEditor);}];
 ["RscText",-1,"Channel name",.49,.21,.31,.04] call _make;
 ["RscEdit",17702,"",.49,.25,.31,.045] call _make;
 ["RscText",-1,"Frequency (radio type is automatic)",.49,.31,.31,.04] call _make;
 ["RscEdit",17703,"111.0",.49,.35,.31,.045] call _make;
 ["RscText",-1,"Code (blank disables protection)",.49,.41,.31,.04] call _make;
 ["RscEdit",17704,"",.49,.45,.31,.045] call _make;
 ["RscText",-1,"ADD frequency / code (blank = frequency preset)",.49,.51,.31,.04] call _make;
 ["RscEdit",17707,"",.49,.55,.15,.045] call _make;
 ["RscEdit",17708,"",.65,.55,.15,.045] call _make;
 private _side = ["RscCombo",17705,"",.49,.62,.31,.045] call _make;
 {_side lbAdd _x;} forEach ["Everyone","BLUFOR","OPFOR","Independent","Civilian"];_side lbSetCurSel 0;
 {
  _x params ["_label","_action","_xpos"];
  private _b = ["RscButton",-1,_label,_xpos,.71,.20,.05] call _make;_b setVariable ["action",_action];
  _b ctrlAddEventHandler ["ButtonClick",{private _c = _this select 0;[_c getVariable "action",ctrlParent _c] call FIELDLINK_FUNC(radios,presetEditor);}];
 } forEach [["NEW","new",.18],["SAVE PRESET","save",.40],["DELETE","delete",.62]];
 ["RscText",17706,"",.18,.78,.64,.04] call _make;
 private _close = ["RscButton",-1,"CLOSE",.62,.83,.20,.035] call _make;_close ctrlAddEventHandler ["ButtonClick",{(ctrlParent (_this select 0)) closeDisplay 2;}];
};
if (_mode in ["load","refresh"]) exitWith {
 private _data = uiNamespace getVariable ["fieldlink_presetEditorData",[0,[],""]];
 _d setVariable ["revision",_data select 0];_d setVariable ["records",_data select 1];_d setVariable ["selected",""];
 private _list = _d displayCtrl 17701;lbClear _list;
 {private _i = _list lbAdd format ["%1  %2  (%3)",_x select 1,[_x select 2] call FIELDLINK_FUNC(radios,formatChannel),_x select 3];_list lbSetData [_i,_x select 0];} forEach (_data select 1);
 (_d displayCtrl 17706) ctrlSetText (_data select 2);
 ["new",_d] call FIELDLINK_FUNC(radios,presetEditor);
};
if (_mode == "new") exitWith {
 (_d displayCtrl 17701) lbSetCurSel -1;
 _d setVariable ["selected",""];
 (_d displayCtrl 17702) ctrlSetText "";(_d displayCtrl 17703) ctrlSetText "111.0";(_d displayCtrl 17704) ctrlSetText "";(_d displayCtrl 17705) lbSetCurSel 0;(_d displayCtrl 17707) ctrlSetText "";(_d displayCtrl 17708) ctrlSetText "";
};
if (_mode == "select") exitWith {
 private _c = _d displayCtrl 17701;private _id = _c lbData lbCurSel _c;
 private _records = _d getVariable ["records",[]];private _i = _records findIf {(_x select 0) == _id};
 if (_i < 0) exitWith {};
 private _r = _records select _i;_d setVariable ["selected",_id];
 (_d displayCtrl 17702) ctrlSetText (_r select 1);(_d displayCtrl 17703) ctrlSetText ([_r select 2] call FIELDLINK_FUNC(radios,formatChannel));
 (_d displayCtrl 17704) ctrlSetText (["",_r select 5] select (_r select 6));(_d displayCtrl 17705) lbSetCurSel (_r select 4);
 (_d displayCtrl 17707) ctrlSetText (if (count _r == 10) then {[_r select 7] call FIELDLINK_FUNC(radios,formatChannel)} else {""});
 (_d displayCtrl 17708) ctrlSetText (if (count _r == 10 && {_r select 9}) then {_r select 8} else {""});
};
private _id = _d getVariable ["selected",""];
if (_mode == "delete" && {_id != ""}) then {["presetDelete",_id,[_d getVariable "revision"]] call FIELDLINK_FUNC(radios,request);};
if (_mode == "save") then {
 private _code = ctrlText (_d displayCtrl 17704);
 private _r = [ctrlText (_d displayCtrl 17702),ctrlText (_d displayCtrl 17703),"",lbCurSel (_d displayCtrl 17705),["0000",_code] select (_code != ""),_code != ""];
 private _a = ctrlText (_d displayCtrl 17707);private _ca = ctrlText (_d displayCtrl 17708);
 if (_a != "") then {_r append [_a,["0000",_ca] select (_ca != ""),_ca != ""];};
 if (([_r] call FIELDLINK_FUNC(radios,presetValidate)) isEqualTo []) exitWith {(_d displayCtrl 17706) ctrlSetText "Enter a name, valid SR/LR frequency and optional four-digit code.";};
 ["presetPut",_id,[_d getVariable "revision",_r]] call FIELDLINK_FUNC(radios,request);
};
