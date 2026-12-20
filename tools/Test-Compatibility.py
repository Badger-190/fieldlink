"""Incompatible mod discovery and the real shared runtime guard; engine UI is not simulated."""
from pathlib import Path
import re, subprocess
root=Path('.')
macro=Path('addons/main/script_macros.hpp').read_text()
guard=re.search(r'^#define FIELDLINK_RUNTIME_GUARD (.+)$',macro,re.M).group(1)+';\n'
exempt={'main/preInit','main/rptLog','main/compatibilityCheck','main/compatibilityMatch','main/compatibilityNotice'}
count=0
for p in Path('addons').glob('*/functions/*.sqf'):
    key=p.parts[1]+'/'+p.stem.removeprefix('fnc_')
    if key not in exempt:
        assert p.read_text().splitlines()[0]=='#include "\\z\\fieldlink\\addons\\main\\script_function.hpp"',p
        count+=1
header=Path('addons/main/script_function.hpp').read_text()
assert 'FIELDLINK_RUNTIME_GUARD;' in header
config=Path('addons/main/config.cpp').read_text()
assert re.search(r'class main_compatibilityCheck.*preStart = 1',config)
assert re.search(r'class main_compatibilityNotice.*postInit = 1',config)
match=Path('addons/main/functions/fnc_compatibilityMatch.sqf').read_text().split('\n',1)[1]
request=Path('addons/radios/functions/fnc_request.sqf').read_text().split('\n',1)[1]
request=request.replace('FIELDLINK_FUNC(radios,server)','testServerCall').replace('FIELDLINK_QFUNC(radios,server)','"testServerCall"').replace('isServer','testServer')
s='matchCTab={'+match+'};\nrequest={'+guard+request+'};\n'
s+=r"""
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
{
 [count ([_x] call matchCTab)>0,"cTab variant missed: "+str _x] call _check;
} forEach [["cTab"],["ctab_main"],["cTab_Devastator"],["BCE_cTab"],["cTab 2.7"],["CTAB_SETTINGS"],["fork_ctab_core"]];
{[([_x] call matchCTab) isEqualTo [],"false positive: "+str _x] call _check;} forEach [["fieldlink_tablet"],["selectable_props"],["A3_Data_F","cba_main","ace_main"],["BCE_main"],[]];
{
 _x params ["_identity","_label"];
 private _result=[[_identity]] call matchCTab;
 [count _result==1 && {(_result select 0 select 0)==_label},"wrong family: "+_identity] call _check;
} forEach [["crowsEW_main","Crows EW"],["Crow's EW","Crows EW"],["CHTR_TFAR_Setter","TFAR Radio Setter"],["Reeveli_TFAR_scribbles","TFAR Scribbles"],["task_force_radio","TFAR"],["tfar_core","TFAR"],["Task Force Arrowhead Radio","TFAR"],["acre_main","ACRE"],["acre_sys_core","ACRE"],["ACRE2","ACRE"]];
[count ([["tfar_core","tfar_handhelds","acre_main","crowsEW_emp"]] call matchCTab)==3,"duplicate family or missing mod"] call _check;
[([["ace_main","acreage","tfartexture","scarecrow"]] call matchCTab) isEqualTo [],"unrelated addon blocked"] call _check;
testServer=true;testCalls=0;testServerCall={testCalls=testCalls+1;};
uiNamespace setVariable ["fieldlink_main_incompatible",true];
private _result=["sync"] call request;
[_result isEqualTo false && {testCalls==0},"blocked runtime request reached server"] call _check;
uiNamespace setVariable ["fieldlink_main_incompatible",false];
["sync"] call request;
[testCalls==1,"clean startup prevented ordinary request"] call _check;
uiNamespace setVariable ["fieldlink_main_incompatible",true];
["sync"] call request;
[testCalls==1,"later direct request bypassed guard"] call _check;
diag_log format ["PASS: %1 compatibility cases",_n];
"""
Path('work/test-compatibility.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-compatibility.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
print('PASS:',count,'runtime function headers audited; preStart/postInit registrations verified.')

check=Path('addons/main/functions/fnc_compatibilityCheck.sqf').read_text().split('\n',1)[1]
fixtures=[
 ('stock','class CfgPatches {class cTab {};};',True),
 ('modern','class CfgPatches {class ctab_main {};};',True),
 ('fork-tag','class CfgPatches {class custom {};};class CfgFunctions {class cTab {};};',True),
 ('mod-name','class CfgMods {class Custom {name="cTab Devastator";dir="@cTab";};};',True),
 ('settings','class cTab_settings {};',True),
 ('mod-dir','class CfgMods {class Custom {name="Renamed fork";dir="@cTab";};};',True),
 ('tfar','class CfgPatches {class task_force_radio {};};',True),
 ('acre','class CfgPatches {class acre_main {};};',True),
 ('crows','class CfgPatches {class crowsEW_main {};};',True),
 ('setter','class CfgPatches {class CHTR_TFAR_Setter {};};',True),
 ('scribbles','class CfgPatches {class Reeveli_TFAR_scribbles {};};',True),
 ('cza','class CfgPatches {class crowsza_main {};class crowsza_tfar {};class crowsza_ace {};class crowsza_drawbuild {};class crowsza_misc {};class crowsza_pingbox {};class crowsza_teleport {};class crowsza_zeus_text {};};class CfgMods {class crowsza {name="Crows Zeus Additions";dir="@Crows Zeus Additions";};};',False),
 ('cza-case','class CfgPatches {class CROWSZA_TFAR {};};',False),
 ('cza-tfar','class CfgPatches {class crowsza_tfar {};class tfar_core {};};',True),
 ('cza-ew','class CfgPatches {class crowsza_tfar {};class crowsEW_main {};};',True),
 ('cza-acre','class CfgPatches {class crowsza_tfar {};class acre_main {};};',True),
 ('cza-ctab','class CfgPatches {class crowsza_tfar {};class ctab_main {};};',True),
 ('cza-setter','class CfgPatches {class crowsza_tfar {};class CHTR_TFAR_Setter {};};',True),
 ('cza-scribbles','class CfgPatches {class crowsza_tfar {};class Reeveli_TFAR_scribbles {};};',True),
 ('clean','class CfgPatches {class fieldlink_tablet {};class selectable_props {};};',False),
]
for name,cfg,blocked in fixtures:
    cfg += ''.join('class '+root+' {};' for root in ['CfgPatches','CfgFunctions','CfgMods'] if ('class '+root+' ') not in cfg)
    Path('work/test-compatibility-config.cpp').write_text(cfg)
    # SQF-VM warns on an absent optional class; shim only that engine lookup.
    fixture_check=check.replace('isClass (configFile >> "cTab_settings")',str(name=='settings').lower())
    program='uiNamespace setVariable ["fieldlink_fnc_main_compatibilityMatch",{'+match+'}];\n'+fixture_check
    program+='\nif ((count (uiNamespace getVariable ["fieldlink_main_incompatibilities",[]]) > 0) isNotEqualTo '+str(blocked).lower()+') then {throw "Missing notice reasons";};'
    program+='\nif ((uiNamespace getVariable ["fieldlink_main_incompatible",false]) isNotEqualTo '+str(blocked).lower()+') then {throw "Detection mismatch";};diag_log "PASS: config detection";'
    Path('work/test-compatibility-config.sqf').write_text(program)
    r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','--input-config','work/test-compatibility-config.cpp','-i','work/test-compatibility-config.sqf'],capture_output=True,text=True)
    out=r.stdout+r.stderr
    assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out,(name,out)
print('PASS:',len(fixtures),'production config-discovery fixtures.')
