"""Regression checks for numbered radio saves and Arsenal allocation races."""
from pathlib import Path
import re, subprocess

def source(name):
    s=Path(f'addons/radios/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    s=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',s)
    s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
    return s

macros=Path('addons/main/script_macros.hpp').read_text()
for name,base in [('FIELDLINK_RADIO_INSTANCE','FIELDLINK_RADIO_BASE'),('FIELDLINK_LR_INSTANCE','FIELDLINK_LR_BASE')]:
    definition=next(x for x in macros.splitlines() if x.startswith('#define '+name+'('))
    assert 'baseWeapon = '+base+';' in definition
    assert 'scopeArsenal = 0;' in definition

for component,base in [('short_range','FIELDLINK_RADIO_BASE'),('long_range','FIELDLINK_LR_BASE')]:
    assert f'ace_arsenal_uniqueBase = {base};' in Path(f'addons/{component}/config.cpp').read_text()
for color in ['green','grey']:
    assert f'ace_arsenal_uniqueBase = "fieldlink_personal_{color}";' in Path('addons/beacon/config.cpp').read_text()

normal=source('normalizeLoadout').replace('getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_radios_item") == 1','_x in testRadios')
normal=normal.replace('getNumber (configFile >> "CfgWeapons" >> _x >> "fieldlink_personal") == 1','(_x find "fieldlink_personal_") == 0').replace('getText (configFile >> "CfgWeapons" >> _x >> "baseWeapon")','testBeacons getOrDefault [_x,_x]').replace('isClass (configFile >> "CfgWeapons" >> _base)','_base in ["fieldlink_personal_green","fieldlink_personal_grey"]')
active=source('arsenalActive').replace('displayNull','objNull')
active=active.replace('!isNull (uiNamespace getVariable ["RscDisplayArsenal",objNull])','testVanilla').replace('!isNull (findDisplay FIELDLINK_ACE_ARSENAL_IDD)','testAce').replace('!isNull (uiNamespace getVariable ["fieldlink_radios_aceArsenalDisplay",objNull])','testAceEvent')
# Exercise the actual late-reply predicate, not a separate copy of the policy.
response=source('assignmentApply')
guard=re.search(r'if \((_assigned != .*?)\) then \{',response).group(1)
guard=guard.replace('((items player)+(assignedItems player))','testInventory')
s='fieldlink_fnc_radios_normalizeLoadout={'+normal+'};\n'
s+='fieldlink_fnc_radios_arsenalActive={'+active+'};\n'
s+='testApply={params ["_assigned","_base"];'+guard+'};\n'
s+=r"""
private _count=0;private _check={params ["_ok","_message"];if (!_ok) then {throw _message;};_count=_count+1;};
testBeacons=createHashMapFromArray [["fieldlink_personal_green_0","fieldlink_personal_green"],["fieldlink_personal_grey_1","fieldlink_personal_grey"]];
testRadios=["fieldlink_radio_152_17","fieldlink_radio_lr_256","fieldlink_radio_152","fieldlink_radio_lr"];
fieldlink_fnc_radios_family={params ["_class"];if ((_class find "fieldlink_radio_lr")==0) then {"fieldlink_radio_lr"} else {"fieldlink_radio_152"}};
private _kit=[["uniform",[["fieldlink_radio_lr_256",1],["bandage",8],["fieldlink_personal_green_0",1],["fieldlink_personal_grey_1",1]]],[],["map","fieldlink_radio_152_17"]];
private _expected=[["uniform",[["fieldlink_radio_lr",1],["bandage",8],["fieldlink_personal_green",1],["fieldlink_personal_grey",1]]],[],["map","fieldlink_radio_152"]];
[_kit] call fieldlink_fnc_radios_normalizeLoadout;
[_kit isEqualTo _expected,"saved numbered SR/LR not normalized"] call _check;
[_kit] call fieldlink_fnc_radios_normalizeLoadout;
[_kit isEqualTo _expected,"normalization not idempotent"] call _check;
testVanilla=false;testAce=false;testAceEvent=false;testInventory=["fieldlink_radio_152"];
{missionNamespace setVariable [_x,true];
 [!( ["fieldlink_radio_152_17","fieldlink_radio_152"] call testApply),"late allocation changes arsenal inventory"] call _check;
 missionNamespace setVariable [_x,false];
} forEach ["testVanilla","testAce","testAceEvent"];
[["fieldlink_radio_152_17","fieldlink_radio_152"] call testApply,"allocation did not resume after arsenal"] call _check;
testInventory=[];
[!(["fieldlink_radio_152_17","fieldlink_radio_152"] call testApply),"removed radio restored by late response"] call _check;
diag_log format ["PASS: %1 production radio Arsenal checks plus SR/LR config mapping",_count];
"""
hooks=Path('addons/compat_ace/functions/fnc_loadoutHooks.sqf').read_text().split('\n',1)[1]
hooks=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',hooks)
hooks=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',hooks)
hooks=re.sub(r'FIELDLINK_VAR\((\w+),(\w+)\)',r'fieldlink_\1_\2',hooks)
hooks=hooks.replace('is3DEN','testEden').replace('player','testPlayer')
s+='\ntestHooks=createHashMap;CBA_fnc_addEventHandler={testHooks set [_this select 0,_this select 1];};\n'+hooks+'\n'+r"""
testPlayer="player";testEden=true;snapshotCalls=0;restoreCalls=0;
fieldlink_fnc_radios_snapshot={snapshotCalls=snapshotCalls+1;["settings"]};
fieldlink_fnc_radios_restore={restoreCalls=restoreCalls+1;};
private _editorKit=[["fieldlink_radio_152_17",1],["fieldlink_personal_grey_1",1]];
private _info=createHashMap;
["editorUnit",_editorKit,_info] call (testHooks get "CBA_loadoutGet");
[_editorKit isEqualTo [["fieldlink_radio_152",1],["fieldlink_personal_grey",1]],"Eden save did not normalize"] call _check;
[snapshotCalls==0 && {count _info==0},"Eden captured unrelated player radio settings"] call _check;
testEden=false;
[testPlayer,[["fieldlink_radio_152_17",1]],_info] call (testHooks get "CBA_loadoutGet");
[snapshotCalls==1 && {(_info get "fieldlink_radios_loadout") isEqualTo ["settings"]},"live player snapshot lost"] call _check;
private _load=[["fieldlink_radio_lr_256",1],["fieldlink_personal_green_0",1]];
["editorUnit",_load] call (testHooks get "CBA_preLoadoutSet");
[_load isEqualTo [["fieldlink_radio_lr",1],["fieldlink_personal_green",1]],"nonplayer load not normalized"] call _check;
["editorUnit",_load,_info] call (testHooks get "CBA_loadoutSet");
[restoreCalls==0,"nonplayer changed live radio state"] call _check;
[testPlayer,_load,_info] call (testHooks get "CBA_loadoutSet");
[restoreCalls==1,"live restoration missing"] call _check;
diag_log format ["PASS: %1 Arsenal and Eden loadout checks",_count];
"""
Path('work/test-radio-arsenal.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-radio-arsenal.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
