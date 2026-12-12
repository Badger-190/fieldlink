#include "..\script_component.hpp"
disableSerialization;
params ["_m"];
private _d = ctrlParent _m; private _edit = _d getVariable ["opsEdit",false];
private _plan = []; private _indices = []; private _sel = _d getVariable ["opsPreview",[]];
if (_sel isEqualTo []) then {_sel = fieldlink_tablet_opsSelection;};
if (_edit && {fieldlink_tablet_role == "Battlefield Commander"}) then {_plan = fieldlink_tablet_opsDraft;} else {
 private _c = fieldlink_tablet_opsCache getOrDefault [_sel select 0,[]];
 if (_c isNotEqualTo [] && {count fieldlink_tablet_opsState >= 4}) then {
  private _i = (fieldlink_tablet_opsState select 3) findIf {(_x select 0) == (_sel select 0) && {(_x select 2) == (_c select 0)}};
  if (_i >= 0) then {_plan = _c select 1; private _idx = _sel select 2;
   if ((_sel select 1) == "command") then {_idx = fieldlink_tablet_opsState select 3 select _i select 4;};
   _indices = if ((_sel select 1) == "all") then {private _all = []; {_all pushBack _forEachIndex;} forEach (_plan select 3); _all} else {[_idx]};
  };
 };
};
if ((_d getVariable ["opsPreviewDraft",-1]) >= 0 && {fieldlink_tablet_role == "Battlefield Commander"}) then {_plan = fieldlink_tablet_opsDraft; _indices = [_d getVariable "opsPreviewDraft"];};
private _colors = [[1,.8,.2,1],[1,.2,.2,1],[.2,.55,1,1],[.2,.9,.35,1],[1,1,1,1],[1,.5,.1,1],[.8,.4,1,1],[.05,.05,.05,1]];
private _line = {params ["_s"]; private _p = _s select 1; for "_n" from 1 to (count _p-1) do {_m drawLine [_p select (_n-1),_p select _n,_colors select (_s param [2,0]),5];};};
private _catalog = call FIELDLINK_FUNC(tablet,catalog);
private _marker = {params ["_mark"]; _mark params ["_pos","_type","_label","_dir","_size"]; private _entry = _catalog select _type;
 _m drawIcon [getText (configFile >> "CfgMarkers" >> (_entry select 1) >> "icon"),_entry select 2,_pos,24,24,0,if (_label == "") then {_entry select 0} else {_label},1,.03,"RobotoCondensed"];
 if (_dir >= 0) then {_m drawIcon ["\A3\ui_f\data\map\markers\military\arrow2_CA.paa",_entry select 2,_pos,12,12,_dir,"",1,.02,"RobotoCondensed"];};
};
private _box = {params ["_r","_name"]; _r params ["_a","_b","_c","_e"]; _m drawRectangle [[(_a+_c)/2,(_b+_e)/2],(_c-_a)/2,(_e-_b)/2,0,[.5,.9,1,.7],""];
 _m drawIcon ["",[.5,.9,1,1],[_a,_e],0,0,0,_name,1,.03,"RobotoCondensed"];
};
private _cacheKey = if (_edit) then {""} else {str [_sel,_indices,(fieldlink_tablet_opsCache getOrDefault [_sel select 0,[-1]]) select 0,_d getVariable ["opsPreviewDraft",-1]]};
if (_plan isNotEqualTo []) then {
 if (_edit || {(_sel select 1) == "all" && {(_d getVariable ["opsPreviewDraft",-1]) < 0}}) then {{[_x] call _line;} forEach (_plan select 1); {[_x] call _marker;} forEach (_plan select 2); {[_x select 2,_x select 0] call _box;} forEach (_plan select 3);} else {
  if (_cacheKey != (_m getVariable ["opsClipKey",""])) then {
   private _lines = []; private _marks = []; private _boxes = [];
   {
    if (_x >= 0 && {_x < count (_plan select 3)}) then {
     private _phase = _plan select 3 select _x; private _r = _phase select 2; _boxes pushBack [_r,_phase select 0];
     {_lines append ([_x,_r] call FIELDLINK_FUNC(tablet,opsClip));} forEach (_plan select 1);
     {private _p = _x select 0; if ((_p select 0) >= (_r select 0) && {(_p select 0) <= (_r select 2)} && {(_p select 1) >= (_r select 1)} && {(_p select 1) <= (_r select 3)}) then {_marks pushBackUnique _x;};} forEach (_plan select 2);
    };
   } forEach _indices;
   _m setVariable ["opsClipKey",_cacheKey]; _m setVariable ["opsClipData",[_lines,_marks,_boxes]];
  };
  private _geometry = _m getVariable ["opsClipData",[[],[],[]]];
  {[_x] call _line;} forEach (_geometry select 0); {[_x] call _marker;} forEach (_geometry select 1); {_x call _box;} forEach (_geometry select 2);
 };
};
private _rect = _d getVariable ["opsRect",[]]; if (_edit && {count _rect == 4}) then {[_rect,"Selected area"] call _box;};
