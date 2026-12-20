#include "\z\fieldlink\addons\main\script_function.hpp"
// Menu flow adapted from cTab 2.7.0, Riouken and Gundy. See ui/ctab-attribution.txt.
// [text, action, value, optional catalogue icon index]
params ["_stage",["_type",0]];
private _catalog = call FIELDLINK_FUNC(tablet,catalog);
private _types = {params ["_ids"]; _ids apply {[(_catalog select _x) select 0,"type",_x,_x]}};
switch (_stage) do {
 case "main": {[
  ["Dot","quickDot",21,21],["Enemy SALUTE","show","enemy",0],
  ["Medical","show","medical",14],["General","show","general",21],
  ["Command and control","show","command",18],["Manoeuvre","show","manoeuvre",42],
  ["Sustainment","show","sustainment",47],["Utility markers","show","utility",22],
  ["Cancel","cancel",[]]]};
 case "enemy": {([[0,1,2,3,52,53,4,5,6,33,34]] call _types)+[["Cancel","cancel",[]]]};
 case "formation": {[["Singular","formation",0],["Fireteam","formation",2],["Squad","formation",3],["Section","formation",4],["Platoon","formation",5],["Cancel","cancel",[]]]};
 case "individual": {([[7,8,9,10,11,12,13]] call _types)+[["Cancel","cancel",[]]]};
 case "medical": {([[14,15,16,17]] call _types)+[["Cancel","cancel",[]]]};
 case "general": {([[18,19,21,35]] call _types)+[["Cancel","cancel",[]]]};
 case "command": {([[36,37,38,39,40,41,50,51]] call _types)+[["Cancel","cancel",[]]]};
 case "manoeuvre": {([[42,43,44,45]] call _types)+[["Cancel","cancel",[]]]};
 case "sustainment": {([[46,47,48,49]] call _types)+[["Cancel","cancel",[]]]};
 case "utility": {([[21,22,23,24,25,26,27,28,29,30,31,32]] call _types)+[["Cancel","cancel",[]]]};
 case "direction": {[["Stationary","heading",-1],["NW","heading",315],["N","heading",0],["NE","heading",45],["W","heading",270],["Sta","heading",-1],["E","heading",90],["SW","heading",225],["S","heading",180],["SE","heading",135],["Cancel","cancel",[]]]};
 case "text": {[["Timestamp","prefix",""],["A + timestamp","prefix","A-"],["B + timestamp","prefix","B-"],["C + timestamp","prefix","C-"],["D + timestamp","prefix","D-"],["E + timestamp","prefix","E-"],["F + timestamp","prefix","F-"],["Custom label","show","label"],["Cancel","cancel",[]]]};
 case "context": {[["Edit","show","edit"],["Delete","delete",[]],["Cancel","cancel",[]]]};
 case "edit": {private _rows = [["Change type","show","main"],["Edit label","show","label"]];if (_type < 14 || {_type in [52,53]}) then {_rows pushBack ["Formation / direction","show","formation"];};_rows+[["Cancel","cancel",[]]]};
 default {[]};
}
