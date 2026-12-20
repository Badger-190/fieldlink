from pathlib import Path
import re,subprocess
code=Path('addons/tablet/functions/fnc_saves.sqf').read_text().split('\n',1)[1]
code=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',code)
namespace=Path('addons/main/functions/fnc_storageNamespace.sqf').read_text().split('\n',1)[1]
namespace=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',namespace)
namespace=namespace.replace('locationNull','objNull').replace('!isNull _cache','_cache isEqualType missionNamespace').replace('createLocation ["NameLocal",[0,0,0],0,0]','missionNamespace').replace('systemChat','diag_log')
s='fieldlink_fnc_tablet_saves={'+code+'};\n'+r"""
fieldlink_fnc_main_storageNamespace={profileNamespace};
fieldlink_fnc_main_storageFlush={true};
fieldlink_fnc_tablet_profile={params ["_p"];if (_p isEqualType [] && {count _p==5}) then {_p} else {[]}};
fieldlink_fnc_tablet_squadValidate={_this select 0};
fieldlink_fnc_tablet_web={lastMessage=+_this;};
fieldlink_fnc_tablet_action={lastAction=+_this;};
files=createHashMap;writeFail=false;
fieldlink_fnc_main_storageFile={params ["_op","_name",["_data",[]]];if (_op=="write") exitWith {if (writeFail) then {false} else {files set [_name,+_data];true}};files getOrDefault [_name,[]] params [["_version",-1]];if (_version == -1) then {["missing",[]]} else {["ok",+(files get _name)]}};
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
uiNamespace setVariable ["fieldlink_storage_writable",true];
fieldlink_tablet_role="Squad Leader";fieldlink_tablet_prefs=["server one preferences"];fieldlink_tablet_access=[0,"Infantry",0,["squad"]];fieldlink_tablet_squadDraft=["first roster"];
profileNamespace setVariable ["fieldlink_phone_prefs",[1,2,3]];
["save","Server One"] call fieldlink_fnc_tablet_saves;
[(profileNamespace getVariable ["fieldlink_tablet_saveNames",[]]) isEqualTo ["Server One"],"name not listed"] call _check;
[count (files get "tablet-Server One") == 2,"file missing"] call _check;
fieldlink_tablet_prefs=["server two preferences"];fieldlink_tablet_squadDraft=["second roster"];
["save","Server Two"] call fieldlink_fnc_tablet_saves;
["load","Server One"] call fieldlink_fnc_tablet_saves;
[lastAction isEqualTo ["restore"],"load bypasses server restore checks"] call _check;
[(profileNamespace getVariable "fieldlink_tablet_profile") select 2 isEqualTo ["server one preferences"],"wrong named setup"] call _check;
[fieldlink_tablet_prefs isEqualTo ["server two preferences"],"load applied preferences before authorization"] call _check;
[(profileNamespace getVariable "fieldlink_phone_prefs") isEqualTo [1,2,3],"tablet load changed phone prefs"] call _check;
[(profileNamespace getVariable "fieldlink_tablet_squadprofile_squad leader") isEqualTo ["first roster"],"wrong roster restored"] call _check;
writeFail=true;["save","Failed"] call fieldlink_fnc_tablet_saves;
[!("Failed" in (profileNamespace getVariable "fieldlink_tablet_saveNames")),"failed save added to list"] call _check;writeFail=false;
["save",""] call fieldlink_fnc_tablet_saves;[count files==2,"empty name saved"] call _check;
files set ["tablet-Server Two",[1,[["fieldlink_phone_prefs",[9]]]]];lastAction=[];
["load","Server Two"] call fieldlink_fnc_tablet_saves;
[lastAction isEqualTo [],"invalid namespace loaded"] call _check;
uiNamespace setVariable ["fieldlink_storage_writable",false];["save","Blocked"] call fieldlink_fnc_tablet_saves;
[!("tablet-Blocked" in files),"damaged settings allowed writes"] call _check;
diag_log format ["PASS: %1 named tablet save checks",_n];
"""
s+='\nfieldlink_fnc_main_storageNamespace={'+namespace+'};\n'+r"""
uiNamespace setVariable ["fieldlink_storage_cache",objNull];
fieldlink_fnc_main_storageFile={ ["missing",[]] };
profileNamespace setVariable ["fieldlink_test_migration",["legacy",42]];
profileNamespace setVariable ["unrelated_test_key",99];
private _cache=call fieldlink_fnc_main_storageNamespace;
[(_cache getVariable "fieldlink_test_migration") isEqualTo ["legacy",42],"legacy settings lost"] call _check;
[isNil {_cache getVariable "unrelated_test_key"},"unrelated profile imported"] call _check;
[(profileNamespace getVariable "fieldlink_test_migration") isEqualTo ["legacy",42],"original profile modified"] call _check;
[uiNamespace getVariable "fieldlink_storage_writable","new store not writable"] call _check;
uiNamespace setVariable ["fieldlink_storage_cache",objNull];
fieldlink_fnc_main_storageFile={ ["error",[]] };
call fieldlink_fnc_main_storageNamespace;
[!(uiNamespace getVariable "fieldlink_storage_writable"),"corrupt store permits overwrite"] call _check;
diag_log format ["PASS: %1 named save and migration checks",_n];
"""
Path('work/test-tablet-saves.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-tablet-saves.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr;print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
