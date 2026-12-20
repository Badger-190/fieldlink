#include "\z\fieldlink\addons\main\script_function.hpp"
params ["_data","_size","_realism",["_explain",false]];
private _fail = {params ["_message"]; [false,_message] select _explain};
if (!(_data isEqualType []) || {count _data != 5}) exitWith {["Invalid request data. Reopen the request form."] call _fail;};
_data params ["_type","_provider","_points","_fields","_token"];
if (!(_type in ["CAS","Medevac","Transport","Air Resupply","Ground Resupply","Artillery Fire Mission"]) || {!(_provider isEqualType "")} || {count _provider > 64} || {_provider == ""} || {!(_token isEqualType "")} || {count _token > 100} || {_token == ""}) exitWith {["Select a support type and provider before sending."] call _fail;};
private _count = if (_type == "Transport") then {2} else {([1,3] select (_type == "CAS" && {_realism}))};
if (!(_points isEqualType []) || {count _points != _count} || {(_points findIf {!(_x isEqualType []) || {count _x != 3} || {(_x findIf {!(_x isEqualType 0) || {!finite _x} || {abs _x > 1000000}}) >= 0} || {(_x select 0) < 0 || {(_x select 0) > _size} || {(_x select 1) < 0} || {(_x select 1) > _size}}}) >= 0}) exitWith {["Select and confirm all required map locations."] call _fail;};
private _keys = ["pilotCallsign","observerCallsign","reference","heading","offset","distance","elevation","description","grid","mark","markColor","markOther","code","laserLine","friendlyGrid","friendlyMark","friendlyColor","egress","remarks","timing","time","frequency","suffix","urgent","surgical","priority","routine","convenience","equipment","litter","ambulatory","security","pickupMark","pickupColor","pickupOther","contamination","dangerClose","highAngle","ammo","fuse","atCommand","splash","flightTime"];
if (!(_fields isEqualType []) || {count _fields > count _keys}) exitWith {["Invalid form data. Reopen the request form."] call _fail;};
private _seen = []; private _valid = true; private _textLength = 0;
{if (!(_x isEqualType []) || {count _x != 2} || {!((_x select 0) in _keys)} || {(_x select 0) in _seen} || {!((_x select 1) isEqualType "")} || {count (_x select 1) > 500}) exitWith {_valid = false;}; _seen pushBack (_x select 0); _textLength = _textLength+count (_x select 1);} forEach _fields;
if (!_valid || {_textLength > 4000}) exitWith {["Check field lengths and duplicate fields."] call _fail;};
private _get = {params ["_key"]; private _i = _fields findIf {(_x select 0) == _key}; if (_i < 0) then {""} else {_fields select _i select 1}};
{
 _x params ["_key","_options"];
 private _value = [_key] call _get;
 if (_value != "" && {!(_value in _options)}) then {_valid = false;};
} forEach [["reference",["IP","BP"]],["offset",["Left","Right"]],["friendlyMark",["Smoke","IR Beacon"]],["pickupMark",["Smoke Signal","None","Other"]],["security",["No enemies","Possible enemy troops","Enemy troops in area","Enemy troops in area, armed escort required"]],["atCommand",["Yes","No"]],["timing",["ASAP","At mission time","After a delay"]]];
if (!_valid) exitWith {["Choose a valid option in the request form."] call _fail;};
private _required = [];
if (_realism && {_type in ["Artillery Fire Mission"]}) then {_required = ["description"];};
if (_type == "CAS" && {_realism}) then {_required = ["reference","heading","elevation","description","mark","friendlyMark"];};
if (_type == "Medevac" && {_realism}) then {_required = ["frequency","equipment","security","pickupMark"];};
private _missing = _required findIf {([_x] call _get) == ""};
if (_missing >= 0) exitWith {
 private _key = _required select _missing;
 private _labels = [["description","Target description"],["reference","IP/BP reference"],["heading","Heading"],["elevation","Target elevation"],["mark","Type of mark"],["friendlyMark","Friendly position marking"],["frequency","Radio frequency"],["equipment","Special equipment"],["security","Pickup security"],["pickupMark","Pickup marking"]];
 private _label = (_labels select (_labels findIf {(_x select 0) == _key})) select 1;
 [_label+" is required."] call _fail
};
private _problem = "";
{_x params ["_kind","_color"]; if (([_kind] call _get) in ["Smoke","Smoke Signal"] && {([_color] call _get) == ""}) then {_valid = false; _problem = "Enter the smoke color for "+_kind+".";};} forEach [["mark","markColor"],["friendlyMark","friendlyColor"],["pickupMark","pickupColor"]];
if (!_valid) exitWith {[_problem] call _fail;};
if (_type == "Medevac" && {_realism}) then {
 private _values = [];
 {private _v = [_x] call _get; if (_v == "" || {(toArray _v findIf {_x < 48 || {_x > 57}}) >= 0} || {count _v > 3}) then {_valid = false; _problem = "Patient counts must be whole numbers from 0 to 999.";}; _values pushBack parseNumber _v;} forEach ["urgent","surgical","priority","routine","convenience","litter","ambulatory"];
 if (((_values select 0)+(_values select 1)+(_values select 2)+(_values select 3)+(_values select 4)) < 1 || {((_values select 0)+(_values select 1)+(_values select 2)+(_values select 3)+(_values select 4)) != ((_values select 5)+(_values select 6))}) then {_valid = false; if (_problem == "") then {_problem = "Patient precedence and litter/ambulatory totals must match and be greater than zero.";};};
 private _eq = (["equipment"] call _get) splitString ",";
 if (_eq isEqualTo [] || {(_eq findIf {!(_x in ["None","Hoist","Extraction Equipment","Ventilator"])}) >= 0} || {"None" in _eq && {count _eq > 1}}) then {_valid = false; _problem = "Select special equipment; None cannot be combined with equipment.";};
};
if (!_valid) exitWith {[_problem] call _fail;};
[true,""] select _explain
