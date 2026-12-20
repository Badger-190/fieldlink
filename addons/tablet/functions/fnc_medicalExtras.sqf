#include "\z\fieldlink\addons\main\script_function.hpp"
// Read only, on the patient owner. Do not call either mod's examination/treatment UI.
params ["_patient","_provider"];
private _rate = -1; private _oxygen = -1; private _critical = false; private _injured = false; private _bleeding = false;
private _lines = [[],[],[],[],[],[]];
private _checks = [];
private _has = {params ["_patch"]; isClass (configFile >> "CfgPatches" >> _patch)};
private _number = {params ["_key"]; private _v = _patient getVariable [_key,-1]; if (_v isEqualType 0 && {finite _v}) then {_v} else {-1}};
if (_provider == "KAT") then {
 if (["kat_breathing"] call _has && {missionNamespace getVariable ["kat_breathing_enable",false]}) then {
  _rate = ["kat_breathing_breathRate"] call _number;
  // KAT 3.2 advanced vitals stores saturation as a fraction in bloodGas.
  if (["kat_vitals"] call _has) then {
   private _gas = _patient getVariable ["kat_circulation_bloodGas",[]];
   if (_gas isEqualType [] && {count _gas >= 3}) then {private _sat = _gas select 2; if (_sat isEqualType 0 && {finite _sat} && {_sat >= 0} && {_sat <= 1}) then {_oxygen = _sat*100;};};
  } else {_oxygen = ["kat_breathing_airwayStatus"] call _number;};
  _checks append [["kat_breathing_pneumothorax",1,"Pneumothorax",false],["kat_breathing_tensionpneumothorax",1,"Tension pneumothorax",true],["kat_breathing_hemopneumothorax",1,"Hemopneumothorax",true],["kat_breathing_deepPenetratingInjury",1,"Deep penetrating chest injury",false]];
  if (_patient getVariable ["kat_breathing_activeChestSeal",false]) then {(_lines select 1) pushBack "Chest seal applied";};
 };
 if (["kat_airway"] call _has && {missionNamespace getVariable ["kat_airway_enable",false]}) then {
  _checks append [["kat_airway_obstruction",0,"Airway obstruction",true],["kat_airway_occluded",0,"Airway occlusion",true]];
  private _item = _patient getVariable ["kat_airway_airway_item",""];
  if (_item != "") then {(_lines select 0) pushBack ("Airway adjunct: "+(_item select [0,100]));};
 };
};
if (_provider == "ACM") then {
 if (["ACM_breathing"] call _has) then {
  _rate = ["ACM_breathing_RespirationRate"] call _number;
  _oxygen = ["ace_medical_spo2"] call _number;
  _checks append [["ACM_breathing_ChestInjury_State",1,"Chest injury",false],["ACM_breathing_Pneumothorax_State",1,"Pneumothorax",false],["ACM_breathing_TensionPneumothorax_State",1,"Tension pneumothorax",true],["ACM_breathing_Hemothorax_State",1,"Hemothorax",false]];
  private _fluid = ["ACM_breathing_Hemothorax_Fluid"] call _number;
  if (_fluid > 0) then {(_lines select 1) pushBack format ["Chest blood accumulation: %1 L",(_fluid toFixed 2)]; _injured = true; if (_fluid > 1.2) then {_critical = true;};};
  _bleeding = (["ACM_breathing_Hemothorax_State"] call _number) > 0;
  if (_patient getVariable ["ACM_breathing_ChestSeal_State",false]) then {(_lines select 1) pushBack "Chest seal applied";};
 };
 if (["ACM_airway"] call _has) then {
  _checks append [["ACM_airway_AirwayObstructionVomit_State",0,"Airway obstruction: vomit",true],["ACM_airway_AirwayObstructionBlood_State",0,"Airway obstruction: blood",true],["ACM_airway_AirwayCollapse_State",0,"Airway collapse",false]];
  {private _item = _patient getVariable [_x,""]; if (_item != "") then {(_lines select 0) pushBack ("Airway adjunct: "+(_item select [0,100]));};} forEach ["ACM_airway_AirwayItem_Oral","ACM_airway_AirwayItem_Nasal"];
  if (_patient getVariable ["ACM_airway_SurgicalAirway_State",false]) then {(_lines select 0) pushBack "Surgical airway present";};
 };
 if (["ACM_damage"] call _has && {(["ACM_damage_InternalBleeding"] call _number) > 0}) then {_bleeding = true; _injured = true; (_lines select 1) pushBack "Internal bleeding (patient-wide)";};
};
{
 _x params ["_key","_part","_label","_red"];
 private _v = _patient getVariable [_key,false];
 if (_v isEqualTo true || {_v isEqualType 0 && {_v > 0}}) then {(_lines select _part) pushBack _label; _injured = true; _critical = _critical || _red;};
} forEach _checks;
private _flags = [_provider,_oxygen,_rate,_critical,_injured,missionNamespace getVariable ["kat_breathing_SpO2_unconscious",75]] call FIELDLINK_FUNC(tablet,medicalRespiratory);
if (_oxygen >= 0) then {(_lines select 1) pushBack format ["SpO2: %1%%",round _oxygen];};
[if (_rate < 0) then {"N/A"} else {str round _rate},_flags select 0,_flags select 1,_bleeding,_lines]
