"""Production EMP policy/state tests with explicit engine/network shims, not runtime proof."""
from pathlib import Path
import re, subprocess

def source(component,name):
    s=Path(f'addons/{component}/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
    s=re.sub(r'FIELDLINK_QFUNC\((\w+),(\w+)\)',r'"fieldlink_fnc_\1_\2"',s)
    return s.replace('serverTime','testTime').replace('FIELDLINK_VEHICLE_RADIO_PREFIX','"VEH:"')

config='''class CfgVehicles {class TestObject {};class ConfigEMP {lf_isEMP=1;lf_emp_range=850;lf_emp_strength=70;};class ChildEMP: ConfigEMP {};class NotEMP {lf_isEMP=0;};};
class CfgWeapons {
 class BaseDevice {testName="BaseDevice";fl_emp_resistance=65;fl_emp_recovery_type="repair";fl_emp_recovery_time=90;};
 class ChildDevice: BaseDevice {testName="ChildDevice";};
 class TimerDevice {testName="TimerDevice";fl_emp_resistance=0;fl_emp_recovery_type="timer";fl_emp_recovery_time=0;};
 class Immune {fl_emp_resistance=100;};
 class Ordinary {testName="Ordinary";};
};'''
Path('work/test-emp-config.cpp').write_text(config)
s='''testInherits={params ["_cfg"];if (getText (_cfg >> "testName")=="ChildDevice") then {configFile >> "CfgWeapons" >> "BaseDevice"} else {configNull}};
testTime=100;testCategory="car";testParent=objNull;testAttached=objNull;testLogic=true;testTurnedOut=false;testEffects=[];
fieldlink_fnc_emp_category={testCategory};fieldlink_fnc_main_rptLog={};
fieldlink_fnc_emp_items={(_this select 0) getVariable ["testItems",[]]};
fieldlink_fnc_emp_electronic={true};
fieldlink_fnc_emp_apply={testApplied pushBack +_this;};
fieldlink_fnc_emp_effects={testEffects pushBack +_this;};
'''
for component,name in [('emp','merge'),('emp','profile'),('main','empDisabled')]:
    code=source(component,name).replace('configOf _object','(configFile >> "CfgVehicles" >> "TestObject")')
    code=code.replace('unitBackpack _object','objNull').replace('objectParent _object','testParent')
    if name=='empDisabled':
        # SQF-VM configName/inheritsFrom walk containment, not Arma class inheritance.
        code=code.replace('configName _cfg','getText (_cfg >> "testName")').replace('inheritsFrom _cfg','([_cfg] call testInherits)')
    s+=f'fieldlink_fnc_{component}_{name}={{'+code+'};\n'
pulse=source('emp','pulse').replace('isServer','true').replace('canSuspend','true')
pulse=re.sub(r'nearestObjects \[ASLToAGL _position,\[.*?\],_radius,true\]','testObjects',pulse)
pulse=pulse.replace('getPosASL _object','(_object getVariable ["testPos",[0,0,0]])').replace('configOf _object','(configFile >> "CfgVehicles" >> "TestObject")')
pulse=pulse.replace('objectParent _object','testParent').replace('attachedTo _object','testAttached').replace('isTurnedOut _object','testTurnedOut').replace('uiSleep 0.005;','')
pulse=pulse.replace('remoteExecCall ["fieldlink_fnc_emp_effects",0]','call fieldlink_fnc_emp_effects')
s+='pulse={'+pulse+'};\n'
tick=source('emp','tick').replace('isServer','true').replace('canSuspend','true').replace('uiSleep 0.001;','').replace('publicVariable "fieldlink_emp_published";','')
tick=tick.replace('_object getHitIndex (_x select 0)','(testHitDamage select (_x select 0))')
s+='tick={'+tick+'};\n'
repair=source('emp','repairAllowed').replace('isClass (configFile >> "CfgPatches" >> "ace_repair")','testACE').replace('alive _unit','testAlive').replace('items _unit','testItems').replace('_unit getUnitTrait "engineer"','testEngineer')
s+='repairAllowed={'+repair+'};\n'
request=source('emp','request').replace('isServer','true').replace('isPlayer _unit','true').replace('isRemoteExecuted','testRemote').replace('remoteExecutedOwner','testSender').replace('owner _unit','testOwner').replace('getAssignedCuratorLogic _unit','testCurator').replace('alive _unit','testAlive').replace('typeOf _target','testTargetClass').replace(',true];','];')
s+='request={'+request+'};\n'
activate=source('emp','activate').replace('_logic isKindOf "Logic"','testLogic').replace('getPosASL _x','[0,0,0]').replace('isServer','true').replace('synchronizedObjects _logic','testSynced').replace(',true];','];').replace('spawn fieldlink_fnc_emp_pulse','call testPulse')
s+='activate={'+activate+'};\n'
transfer=source('emp','transfer').replace('isServer','true').replace('isRemoteExecuted','testRemote').replace('remoteExecutedOwner','testSender').replace('owner _unit','testOwner').replace(',true];','];')
s+='transfer={'+transfer+'};\n'
convert=source('emp','convert').replace('isServer','true').replace(',true];','];')
s+='convert={'+convert+'};\n'
register=source('emp','register').replace('isServer','true').replace('is3DEN','false').replace('configOf _object','(configFile >> "CfgVehicles" >> testConfigClass)').replace(',true];','];').replace('remoteExecCall ["fieldlink_fnc_emp_device",0,_object]','call testBind')
s+='fieldlink_fnc_emp_register={'+register+'};\n'
device=source('emp','device').replace('isRemoteExecuted','testRemote').replace('remoteExecutedOwner','testSender').replace('hasInterface','true').replace('_object addAction','testScroll pushBack')
s+='bindDevice={'+device+'};\n'
s+=r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _o="TestObject" createVehicle [0,0,0];
private _m=[[],"radio","timer",60,20,100] call fieldlink_fnc_emp_merge;
[_m isEqualTo ["radio",160,"timer",20],"timer deadline"] call _check;
_m=[_m,"radio","timer",5,10,110] call fieldlink_fnc_emp_merge;
[_m isEqualTo ["radio",160,"timer",20],"weak repeat cannot shorten or weaken"] call _check;
_m=[_m,"radio","timer",70,80,110] call fieldlink_fnc_emp_merge;
[_m isEqualTo ["radio",180,"timer",80],"long repeat extends"] call _check;
_m=[_m,"radio","repair",0,5,120] call fieldlink_fnc_emp_merge;
[_m isEqualTo ["radio",-2,"repair",80],"repair overrides timer"] call _check;
_m=[_m,"radio","timer",500,2,130] call fieldlink_fnc_emp_merge;
[(_m select 1)==-2 && {(_m select 2)=="repair"},"timer cannot clear repair"] call _check;
_m=[[],"radio","timer",0,1,100] call fieldlink_fnc_emp_merge;
[(_m select 1)==-1,"zero never recovers"] call _check;
_m=[_m,"radio","timer",100,1,100] call fieldlink_fnc_emp_merge;
[(_m select 1)==-1,"permanent is not shortened"] call _check;
fieldlink_emp_resistance_car=20;fieldlink_emp_equipmentTime=300;fieldlink_emp_arcadeTime=120;
[([_o,"",1] call fieldlink_fnc_emp_profile) isEqualTo [20,"repair",300,"car"],"realism vehicle defaults"] call _check;
[([_o,"",0] call fieldlink_fnc_emp_profile) isEqualTo [20,"timer",120,"car"],"arcade timer"] call _check;
[([_o,"ChildDevice",1] call fieldlink_fnc_emp_profile) isEqualTo [65,"repair",90,"equipment"],"inherited config"] call _check;
[([_o,"TimerDevice",1] call fieldlink_fnc_emp_profile) isEqualTo [0,"timer",0,"equipment"],"explicit config zeros"] call _check;
_o setVariable ["fl_emp_resistance",0];_o setVariable ["fl_emp_recovery_type","timer"];_o setVariable ["fl_emp_recovery_time",0];
[([_o,"ChildDevice",1] call fieldlink_fnc_emp_profile) isEqualTo [0,"timer",0,"equipment"],"object overrides class including zero"] call _check;
[([_o,"ChildDevice",0] call fieldlink_fnc_emp_profile) isEqualTo [0,"timer",120,"equipment"],"arcade keeps timed recovery despite class"] call _check;
_o setVariable ["fl_emp_resistance",-1];_o setVariable ["fl_emp_recovery_type",""];_o setVariable ["fl_emp_recovery_time",-1];
[([_o,"",1] call fieldlink_fnc_emp_profile select 1)=="repair","empty override inherits repair"] call _check;
_o setVariable ["fieldlink_emp_outages",[["BaseDevice",160,"timer",10]]];
[([_o,"ChildDevice"] call fieldlink_fnc_main_empDisabled),"child item inherits fault"] call _check;
[!([_o,"Ordinary"] call fieldlink_fnc_main_empDisabled),"unaffected item works"] call _check;
testTime=160;[!([_o,"ChildDevice"] call fieldlink_fnc_main_empDisabled),"deadline expires at exact time"] call _check;
testTime=100;_o setVariable ["fieldlink_emp_outages",[["*",-2,"repair",50]]];
[([_o,"Ordinary"] call fieldlink_fnc_main_empDisabled),"whole object disables contained function"] call _check;
[!([_o,"intercom"] call fieldlink_fnc_main_empDisabled),"intercom independent of vehicle whole fault"] call _check;
_o setVariable ["fieldlink_emp_outages",[["intercom",-2,"repair",50]]];
[([_o,"intercom"] call fieldlink_fnc_main_empDisabled),"intercom own fault"] call _check;
[!([_o] call fieldlink_fnc_main_empDisabled),"intercom does not disable engine"] call _check;
_o setVariable ["fieldlink_emp_outages",[]];
fieldlink_emp_radioFaults=createHashMapFromArray [["ChildDevice",["ChildDevice",-1,"timer",10]]];
[([_o,"ChildDevice"] call fieldlink_fnc_main_empDisabled),"unique radio registry follows identity"] call _check;
fieldlink_emp_radioFaults=createHashMap;
[!([objNull] call fieldlink_fnc_main_empDisabled),"null safe"] call _check;
testObjects=[_o];_o setVariable ["testPos",[0,0,0]];testApplied=[];
[[0,0,0],100,100,1,[true,false,false],false] call pulse;
[count testApplied==1 && {((testApplied select 0) select 1)=="*"},"vehicle target only"] call _check;
[count testEffects==0,"effects false suppresses all sounds"] call _check;
_o setVariable ["fl_emp_resistance",100];testApplied=[];
[[0,0,0],100,100,1,[true,true,true],false] call pulse;
[count testApplied==0,"resistance 100 immune"] call _check;
_o setVariable ["fl_emp_resistance",0];testApplied=[];
[[0,0,0],100,100,1,[false,false,true],false] call pulse;
[count testApplied==1 && {((testApplied select 0) select 1)=="intercom"},"independent intercom target"] call _check;
_o setVariable ["testPos",[99,0,0]];testApplied=[];
[[0,0,0],100,100,1,[true,true,true],false] call pulse;
[count testApplied==0,"weak pulse edge below thresholds"] call _check;
_o setVariable ["testPos",[0,0,0]];testApplied=[];
[[0,0,0],100,0,1,[true,true,true],false] call pulse;
[count testApplied==0,"zero power no outage"] call _check;
testApplied=[];
[[0,0,0],100,100,1,[false,false,false],false] call pulse;
[count testApplied==0,"disabled target categories untouched"] call _check;
testApplied=[];
[[0,0,0],100,100,0,[true,false,false],true] call pulse;
[count testEffects==2,"one blast and one affected object spark"] call _check;
[((testApplied select 0) select 2 select 1)=="timer","arcade pulse uses timer"] call _check;

// Real repair expiry logic, including damage-owner acknowledgement.
fieldlink_fnc_emp_recover={params ["_object","_key"];testRecovered pushBack _key;_object setVariable ["fieldlink_emp_outages",(_object getVariable ["fieldlink_emp_outages",[]]) select {(_x select 0)!=_key}];};
fieldlink_emp_affected=[_o];fieldlink_emp_published=[];testRecovered=[];testHitDamage=[0.2];
_o setVariable ["fieldlink_emp_outages",[["*",-2,"repair",50],["intercom",-2,"repair",50],["TimerDevice",150,"timer",20]]];
_o setVariable ["fieldlink_emp_repairHits",[[0,0.2]]];_o setVariable ["fieldlink_emp_damageAt",90];
call tick;[count testRecovered==0,"unacknowledged damage not treated as repair"] call _check;
_o setVariable ["fieldlink_emp_damageApplied",true];testHitDamage=[0.95];
call tick;[count testRecovered==0,"unrepaired hitpoint stays offline"] call _check;
testHitDamage=[0.6];call tick;
[testRecovered isEqualTo ["*","intercom"],"normal repair restores vehicle and intercom"] call _check;
[testHitDamage isEqualTo [0.6],"recovery never heals battle damage"] call _check;
testTime=150;call tick;
[(testRecovered select 2)=="TimerDevice" && {count fieldlink_emp_affected==0},"timer cleanup prunes affected list"] call _check;
private _unit="TestObject" createVehicle [0,0,0];testAlive=true;testACE=false;testEngineer=false;testItems=[];
_o setVariable ["fieldlink_emp_repairHits",[]];
[!([_unit,_o] call repairAllowed),"untrained without toolkit cannot repair"] call _check;
testItems=["ToolKit"];[([_unit,_o] call repairAllowed),"vanilla toolkit permitted"] call _check;
testACE=true;[!([_unit,_o] call repairAllowed),"ACE engineer required"] call _check;
_unit setVariable ["ace_isEngineer",1];[([_unit,_o] call repairAllowed),"ACE engineer with toolkit"] call _check;
_unit setVariable ["ACE_isUnconscious",true];[!([_unit,_o] call repairAllowed),"unconscious repair rejected"] call _check;
_unit setVariable ["ACE_isUnconscious",false];_o setVariable ["fieldlink_emp_repairHits",[[0,0]]];
[!([_unit,_o] call repairAllowed),"vehicle hitpoint faults require actual vehicle repair"] call _check;
_o setVariable ["fieldlink_emp_repairHits",[]];
// Network authority and activation gates.
testRemote=true;testOwner=7;testSender=8;testCurator=_unit;testTargetClass="fieldlink_emp_zeus";
_o setVariable ["fl_emp_resistance",-1];
[_unit,"protection",_o,[100,"timer",0,100]] call request;
[(_o getVariable "fl_emp_resistance")==-1,"spoofed sender rejected"] call _check;
testSender=7;testCurator=objNull;
[_unit,"protection",_o,[100,"timer",0,100]] call request;
[(_o getVariable "fl_emp_resistance")==-1,"non Zeus cannot change protection"] call _check;
testCurator=_unit;
[_unit,"protection",_o,[100,"timer",0,100]] call request;
[(_o getVariable "fl_emp_resistance")==100 && {(_o getVariable "fl_emp_recovery_time")==0},"Zeus overrides accepted"] call _check;
[_unit,"protection",_o,[0,"bad",0,0]] call request;
[(_o getVariable "fl_emp_resistance")==100,"invalid recovery rejects entire change"] call _check;
testPulseCalls=[];testPulse={testPulseCalls pushBack _this;};testSynced=[];
[([_o] call activate),"one shot first activation"] call _check;
[!([_o] call activate),"same frame duplicate blocked"] call _check;
testTime=500;[!([_o] call activate),"one shot stays consumed after cooldown"] call _check;
_o setVariable ["Reusable",true];[([_o] call activate),"reusable after cooldown"] call _check;
[count testPulseCalls==2,"only accepted pulses dispatched"] call _check;

testTime=100;testSender=7;testOwner=7;testRemote=true;fieldlink_emp_affected=[];
_o setVariable ["fieldlink_emp_outages",[]];_o setVariable ["testItems",["ChildDevice"]];
_unit setVariable ["testItems",[]];_unit setVariable ["fieldlink_emp_outages",[["ChildDevice",200,"timer",80]]];
[_unit,_o,"ChildDevice",false] call transfer;
[(_o getVariable "fieldlink_emp_outages") isEqualTo [["ChildDevice",200,"timer",80]],"drop retains original deadline and strength"] call _check;
[(_unit getVariable "fieldlink_emp_outages") isEqualTo [],"drop clears departed item from owner"] call _check;
_o setVariable ["testItems",[]];_unit setVariable ["testItems",["ChildDevice"]];testSender=8;
[_unit,_o,"ChildDevice",true] call transfer;
[(_unit getVariable "fieldlink_emp_outages") isEqualTo [],"spoofed inventory transfer blocked"] call _check;
testSender=7;[_unit,_o,"ChildDevice",true] call transfer;
[(_unit getVariable "fieldlink_emp_outages") isEqualTo [["ChildDevice",200,"timer",80]],"pickup retains fault"] call _check;
_unit setVariable ["testItems",["ChildDevice"]];_o setVariable ["testItems",["ChildDevice"]];
[_unit,_o,"ChildDevice",false] call transfer;
[count (_unit getVariable "fieldlink_emp_outages")==1,"identical remaining copies retain class fault"] call _check;
testApplied=[];_o setVariable ["fieldlink_emp_outages",[["*",200,"timer",80]]];_o setVariable ["testItems",[]];
[_o,"*",_unit,"TimerDevice"] call convert;
[((testApplied select 0) select 1)=="TimerDevice" && {((testApplied select 0) select 2 select 2)==100},"packing uses remaining duration not full reset"] call _check;
[(_o getVariable "fieldlink_emp_outages") isEqualTo [],"converted source cleaned"] call _check;

testCategory="car";testObjects=[_o];testApplied=[];_o setVariable ["testPos",[0,0,0]];_o setVariable ["fl_emp_resistance",0];
[[0,0,0],100,100,1,[true,true,true],false,[_o]] call pulse;
[count testApplied==0,"emitter immune to own pulse including equipment and intercom"] call _check;
testParent=_unit;testApplied=[];
[[0,0,0],100,100,1,[true,true,true],false,[_unit]] call pulse;
[count testApplied==0,"occupant of protected emitter skipped"] call _check;
testParent=objNull;testAttached=_unit;
[[0,0,0],100,100,1,[true,true,true],false,[_unit]] call pulse;
[count testApplied==0,"attached source equipment protected"] call _check;
testAttached=objNull;testApplied=[];
[[0,0,0],100,100,1,[true,false,false],false,[]] call pulse;
[count testApplied==1,"external pulse still affects emitter"] call _check;
testConfigClass="NotEMP";testBinds=0;testBind={testBinds=testBinds+1;};private _device="TestObject" createVehicle [0,0,0];
[!([_device] call fieldlink_fnc_emp_register),"lf_isEMP zero opts out"] call _check;
testConfigClass="ChildEMP";[([_device] call fieldlink_fnc_emp_register),"inherited custom device registers"] call _check;
[(_device getVariable "Radius")==850 && {(_device getVariable "Power")==70},"custom range and strength read"] call _check;
[(_device getVariable "fieldlink_emp_device")==_device && {_device getVariable "PlayerActivation"},"config device offers player activation"] call _check;
[_device] call fieldlink_fnc_emp_register;[testBinds==1,"registration idempotent"] call _check;
testLogic=false;testPulseCalls=[];[([_device] call activate),"script activates custom device"] call _check;
[((testPulseCalls select 0) select 1)==850 && {((testPulseCalls select 0) select 2)==70},"script uses class settings"] call _check;
[((testPulseCalls select 0) select 6) isEqualTo [_device],"script protects emitting object"] call _check;

testSender=2;testActions=[];testScroll=[];
ace_interact_menu_fnc_createAction={_this};ace_interact_menu_fnc_addActionToObject={testActions pushBack _this;};
[_device] call bindDevice;[_device] call bindDevice;
[count testScroll==1 && {count testActions==1},"ACE and scroll actions bind once"] call _check;
[((testActions select 0) select 2) isEqualTo [],"ACE action on actual object root"] call _check;
private _action=(testActions select 0) select 3;private _target=_device;
[!([] call (_action select 4)),"spent one shot action hidden"] call _check;
_device setVariable ["fieldlink_emp_fired",false];_device setVariable ["fieldlink_emp_next",0];
[([] call (_action select 4)),"ready device action visible"] call _check;
_device setVariable ["PlayerActivation",false];[!([] call (_action select 4)),"manual activation can be disabled"] call _check;
diag_log format ["PASS: %1 EMP state, protection, pulse and availability checks",_n];
'''
Path('work/test-emp.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','--input-config','work/test-emp-config.cpp','-i','work/test-emp.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print('\n'.join(l for l in out.splitlines() if 'PASS:' in l or '[ERR]' in l))
assert 'PASS:' in out and '[ERR]' not in out,out
