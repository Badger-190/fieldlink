#include "\z\fieldlink\addons\main\script_function.hpp"
// Read on the patient's owning machine. No treatment calls or state changes.
params ["_patient",["_detail",false]];
private _ace = !isNil "ace_medical_status_fnc_getBloodPressure";
private _provider = [_ace,isClass (configFile >> "CfgPatches" >> "kat_main"),isClass (configFile >> "CfgPatches" >> "ACM_core")] call FIELDLINK_FUNC(tablet,medicalProvider);
private _extras = if (_provider in ["KAT","ACM"]) then {[_patient,_provider] call FIELDLINK_FUNC(tablet,medicalExtras)} else {["N/A",false,false,false,[[],[],[],[],[],[]]]};
private _alive = alive _patient;
private _down = _alive && {lifeState _patient == "INCAPACITATED" || {_patient getVariable ["ACE_isUnconscious",false]}};
private _bp = "N/A"; private _hr = "N/A"; private _blood = "N/A"; private _bleeding = false;
private _arrest = false; private _hemorrhage = 0; private _unstable = false;
private _injured = damage _patient > 0.05;
private _parts = [];
private _labels = ["Head","Torso","Left arm","Right arm","Left leg","Right leg"];
if (_ace) then {
 private _pressure = [_patient] call ace_medical_status_fnc_getBloodPressure;
 _bp = format ["%1/%2",round (_pressure select 1),round (_pressure select 0)];
 private _rate = _patient getVariable ["ace_medical_heartRate",80]; _hr = str round _rate;
 _hemorrhage = (round (_patient getVariable ["ace_medical_hemorrhage",0])) max 0 min 4;
 _blood = ["Normal","Some blood lost","A lot of blood lost","Large amount lost","Massive blood loss"] select _hemorrhage;
 _bleeding = (_patient getVariable ["ace_medical_woundBleeding",0]) > 0;
 _arrest = _patient getVariable ["ace_medical_inCardiacArrest",false];
 // Conservative game indicators; do not label a recoverable arrest as dead.
 _unstable = _rate < 40 || {_rate > 180} || {(_pressure select 1) < 80};
 if (_provider == "ACM") then {
  private _meanPressure = ((_pressure select 1)+2*(_pressure select 0))/3;
  _unstable = _rate < 40 || {_rate > 220} || {_meanPressure < 55} || {_meanPressure > 200};
 };
 _injured = _injured || {_patient getVariable ["ace_medical_inPain",false]};
 private _fractures = _patient getVariable ["ace_medical_fractures",[0,0,0,0,0,0]];
 private _splints = if (_provider == "ACM" && {isClass (configFile >> "CfgPatches" >> "ACM_disability")}) then {_patient getVariable ["ACM_disability_SplintStatus",[0,0,0,0,0,0]]} else {[0,0,0,0,0,0]};
 private _tourniquets = _patient getVariable ["ace_medical_tourniquets",[0,0,0,0,0,0]];
 private _woundSources = [["ace_medical_openWounds",""],["ace_medical_bandagedWounds","Bandaged: "],["ace_medical_stitchedWounds","Stitched: "]];
 if (_provider == "ACM" && {isClass (configFile >> "CfgPatches" >> "ACM_damage")}) then {_woundSources append [["ACM_damage_ClottedWounds","Clotted: "],["ACM_damage_WrappedWounds","Wrapped: "]];};
 private _names = missionNamespace getVariable ["ace_medical_damage_woundClassNames",[]];
 {
  private _part = _x; private _i = _forEachIndex; private _lines = +(_extras select 4 select _i);
  if ((_fractures param [_i,0]) != 0) then {_injured = true; _lines pushBack (["Fracture","Splinted fracture"] select ((_fractures select _i) == -1 || {(_splints param [_i,0]) != 0}));};
  if ((_tourniquets param [_i,0]) > 0) then {_injured = true; _lines pushBack "Tourniquet applied";};
  {
   _x params ["_variable","_prefix"];
   private _wounds = _patient getVariable [_variable,createHashMap];
   // Current ACE uses a body-part hashmap; older ACE uses a six-part array.
   private _entries = if (_wounds isEqualType []) then {_wounds param [_i,[]]} else {_wounds getOrDefault [_part,[]]};
   {
    _x params ["_class","_amount"];
    if (_amount > 0) then {
     _injured = true;
     if (_detail) then {
      private _type = _names param [floor (_class/10),""];
      private _key = format ["STR_ace_medical_damage_%1_%2",_type,["Minor","Medium","Large"] param [_class mod 10,"Minor"]];
      private _text = localize _key;
      if (_text == "" || {_text == _key}) then {_text = "Wound "+str _class;};
      _lines pushBack format ["%1%2 x %3",_prefix,ceil _amount,_text];
     };
    };
   } forEach _entries;
  } forEach _woundSources;
  if (_detail) then {_parts pushBack [_labels select _i,(_lines select [0,24]) apply {_x select [0,160]}];};
 } forEach ["head","body","leftarm","rightarm","leftleg","rightleg"];
} else {
 if (_detail) then {
  private _hit = getAllHitPointsDamage _patient;
  if (count _hit == 3) then {
   {if (_x > 0.01) then {_parts pushBack [(_hit select 0 select _forEachIndex) select [0,64],[format ["Damage: %1%%",round (_x*100)]]];};} forEach (_hit select 2);
  };
  _parts = _parts select [0,24];
 };
};
_unstable = _unstable || (_extras select 1);
_injured = _injured || (_extras select 2);
_bleeding = _bleeding || (_extras select 3);
private _severity = [_alive,_down,_arrest,_hemorrhage,_bleeding,_injured,_unstable] call FIELDLINK_FUNC(tablet,medicalSeverity);
private _status = if (!_alive) then {"Dead"} else {if (_arrest) then {"Cardiac arrest"} else {if (_down) then {"Unconscious / incapacitated"} else {if (_unstable) then {"Unstable vitals"} else {(["Conscious","Injured"] select (_injured))}}}};
[_provider,_severity,_status,_bp,_hr,_extras select 0,_blood,_bleeding,_parts]
