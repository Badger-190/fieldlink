"""Production placed-radio Zeus authoring, with explicit engine/network shims."""
from pathlib import Path
import re, subprocess

def source(name):
    s=Path(f'addons/radios/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
    return s.replace('FIELDLINK_LR_BASE','"LR"')
code=source('worldConfigure')
for a,b in {'getAssignedCuratorLogic _unit':'testCurator','objectFromNetId _id':'testTarget','_object isKindOf "fieldlink_radio_station"':'testStation','curatorEditableObjects _curator':'testEditable','damage _object':'testDamage','getText (configOf _object >> "fieldlink_radioClass")':'testClass','serverTime':'testTime','typeOf _logic':'testLogicType'}.items():code=code.replace(a,b)
code=code.replace('remoteExecCall [FIELDLINK_QFUNC(radios,presetResponse),owner _unit]','call testResponse')
s='fieldlink_fnc_radios_worldProfile={'+source('worldProfile')+'};\nconfigure={'+code+'};\n'
s+=r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _u="Land_HelipadEmpty_F" createVehicle [0,0,0];private _o="Land_HelipadEmpty_F" createVehicle [0,0,0];private _c="Land_HelipadEmpty_F" createVehicle [0,0,0];private _logic="Land_HelipadEmpty_F" createVehicle [0,0,0];
testCurator=_c;testTarget=_o;testStation=true;testEditable=[_o,_logic];testDamage=0;testClass="LR";testTime=10;testLogicType="fieldlink_worldRadioZeus";testResponses=[];testRegistered=0;
fieldlink_fnc_main_rptLog={};fieldlink_fnc_radios_base={_this select 0};fieldlink_fnc_radios_worldRegister={testRegistered=testRegistered+1;};testResponse={testResponses pushBack _this;};
fieldlink_radios_presets=createHashMapFromArray [["1",["LR Net",300,"LR",0,"1234",true,310,"5678",true]],["2",["SR Net",1110,"SR",0,"0000",false]]];
private _plan=[30,30.1,[["Command",40,41,"1234","5678"]],1,[1]];
[_u,"worldSave","radio",[_plan,0]] call configure;[isNil {_o getVariable "fieldlink_worldProfile"},"unsolicited save accepted"] call _check;
[_u,"worldEdit","radio",[_logic]] call configure;[count testResponses==1,"editor response missing"] call _check;
private _data=(testResponses select 0) select 1;
[count (_data select 3)==1 && {(_data select 3 select 0) isEqualTo ["LR Net",30,31,"1234","5678"]},"compatible mission channels/codes lost"] call _check;
[(_u getVariable "fieldlink_worldEditor" select 0)==_o,"session not established"] call _check;
[_u,"worldSave","radio",[_plan,0]] call configure;
[(_o getVariable "fieldlink_worldRevision")==1 && {testRegistered==1},"valid save failed"] call _check;
private _profile=_o getVariable "fieldlink_worldProfile";
[(_profile select 0 select 0)==400 && {(_profile select 0 select 1)==410},"default tuning not applied"] call _check;
[(_profile select 1) isEqualTo [[400,1234,1]],"monitor plan not applied"] call _check;
[(_profile select 0 select 9),"speaker not enabled"] call _check;
[parseSimpleArray (_o getVariable "fieldlink_worldPlan") isEqualTo _plan,"reopen plan lost"] call _check;
[_u,"worldSave","radio",[[32,33,[],0,[]],0]] call configure;[(_o getVariable "fieldlink_worldRevision")==1,"stale save overwrote radio"] call _check;
[_u,"worldSave","radio",[[111,112,[],0,[]],1]] call configure;[(_o getVariable "fieldlink_worldRevision")==1,"wrong-band save accepted"] call _check;
testCurator=objNull;[_u,"worldSave","radio",[_plan,1]] call configure;[testRegistered==1,"revoked curator accepted"] call _check;
testCurator=_c;testEditable=[];[_u,"worldSave","radio",[_plan,1]] call configure;[testRegistered==1,"noneditable target accepted"] call _check;
testEditable=[_o];testDamage=1;[_u,"worldSave","radio",[_plan,1]] call configure;[testRegistered==1,"destroyed target accepted"] call _check;
testDamage=0;testStation=false;[_u,"worldSave","radio",[_plan,1]] call configure;[testRegistered==1,"nonstation accepted"] call _check;
testStation=true;testTime=2000;[_u,"worldSave","radio",[_plan,1]] call configure;[testRegistered==1,"expired session accepted"] call _check;
testTime=10;testClass="SR";[_u,"worldSave","radio",[[111,112,[],0,[]],1]] call configure;[(_o getVariable "fieldlink_worldProfile" select 0 select 0)==1110,"SR setup failed"] call _check;
diag_log format ["PASS: %1 placed-radio Zeus checks",_n];
'''
# SQF-VM lacks parseSimpleArray; compile only the trusted arrays in these fixtures.
s=s.replace('parseSimpleArray','call compile')
# VM also lacks hashmap forEach; iterate the same fixture keys and values.
s=s.replace('private _r = _y;', 'private _r = fieldlink_radios_presets get _x;').replace('forEach (missionNamespace getVariable ["fieldlink_radios_presets",createHashMap])','forEach keys fieldlink_radios_presets')
Path('work/test-world-radio-zeus.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-world-radio-zeus.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
