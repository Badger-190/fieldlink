"""Production assignment and tablet admission checks; engine calls are explicit shims."""
from pathlib import Path
import re, subprocess

def src(component,name):
 s=Path(f'addons/{component}/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
 s=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',s)
 s=re.sub(r'FIELDLINK_VAR\((\w+),(\w+)\)',r'fieldlink_\1_\2',s)
 s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
 return s.replace('FIELDLINK_LR_BASE','"LR"').replace('FIELDLINK_RADIO_POOL','4')
a=src('radios','allocate').replace('(allUnits + allDeadMen)','testUnits').replace('serverTime','testTime').replace('isClass (configFile >> "CfgWeapons" >> _candidate)','true').replace('items _unit','testItems').replace('assignedItems _unit','[]').replace('unitBackpack _unit','testBackpack').replace(',true];','];').replace('netId _unit','"unit"')
apply=src('radios','assignmentApply').replace('player','testUnit').replace('diag_tickTime','testTime')
for a1,b in {'items testUnit':'testItems','assignedItems testUnit':'testLinked','uniformItems testUnit':'testItems','vestItems testUnit':'[]'}.items():apply=apply.replace(a1,b)
for cmd in ['addItemToUniform','addItemToVest','addItemToBackpack','linkItem','removeItem','unlinkItem']:
 apply=re.sub(r'testUnit '+cmd+r' (_\w+);',r'["'+cmd+r'",\1] call testItemOp;',apply)
apply=apply.replace('systemChat ', 'testNotices pushBack ')
tablet=src('tablet','server').split('private _uid =')[0]
for a1,b in {'isServer':'true','isPlayer _unit':'true','isRemoteExecuted':'testRemote','remoteExecutedOwner':'testSender','owner _unit':'testOwner','alive _unit':'testAlive','netId _unit':'"unit"','items _unit+assignedItems _unit':'testTabletItems','getText (configFile >> "CfgWeapons" >> _x >> "fieldlink_deviceType")':'"Tablet"'}.items():tablet=tablet.replace(a1,b)
tablet=tablet.replace('remoteExecCall ["fieldlink_fnc_tablet_response",_owner]','call testReply')
ack=src('radios','server').split('if (_action in ["worldEdit"')[0]
for a1,b in {'isServer':'true','isPlayer _unit':'true','isRemoteExecuted':'testRemote','remoteExecutedOwner':'testSender','owner _unit':'testOwner','hasInterface':'false','netId _unit':'"unit"'}.items():ack=ack.replace(a1,b)
response=src('radios','response').split('fieldlink_radios_presetClient')[0].replace('FIELDLINK_RADIO_BASE','"SR"').replace('hasInterface','true').replace('isRemoteExecuted','testRemote').replace('remoteExecutedOwner','testSender').replace('isServer','true').replace('player','testUnit')
s='radioResponse={'+response+'};\nallocate={'+a+'};\napplyAssignment={'+apply+'};\ntablet={'+tablet+'true};\nack={'+ack+'};\n'
s+=r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
testUnit="Land_HelipadEmpty_F" createVehicle [0,0,0];testOther="Land_HelipadEmpty_F" createVehicle [0,0,0];testBackpack="Land_HelipadEmpty_F" createVehicle [0,0,0];
testUnits=[testUnit,testOther];testTime=10;testItems=["SR"];testLinked=[];testInventory=["SR"];testRemote=true;testOwner=7;testSender=7;testAlive=true;testTabletItems=[];testAvailable="";testArsenal=false;testFail=false;testRemoveFail=false;testNotices=[];testReplies=[];testAcks=[];testLogs=[];testDebug=false;
fieldlink_fnc_main_rptLog={if (testDebug) then {testLogs pushBack (call (_this select 0));};};
fieldlink_fnc_main_empDisabled={false};fieldlink_fnc_radios_defaults={[1110,1111,false,"0000",false,"0000",7,0,0,false]};
fieldlink_fnc_radios_inventory={params ["_u"];if (_u==testUnit) then {testInventory} else {[]}};
fieldlink_fnc_radios_isPrototype={(_this select 0) in ["SR","LR"]};
fieldlink_fnc_radios_family={(_this select 0) select [0,2]};
fieldlink_fnc_radios_arsenalActive={testArsenal};
fieldlink_fnc_radios_request={testAcks pushBack _this;};
fieldlink_fnc_main_deviceItem={testAvailable};
testReply={testReplies pushBack _this;};
fieldlink_radios_states=createHashMap;
private _r=[testUnit,testInventory] call allocate;
[_r select 0=="SR_1" && {count fieldlink_radios_states==1},"initial reservation"] call _check;
for "_i" from 1 to 300 do {testTime=testTime+2;_r=[testUnit,testInventory] call allocate;};
[_r select 0=="SR_1" && {count fieldlink_radios_states==1},"retry exhausted IDs"] call _check;
[testUnit,"allocateAck","SR_1",[]] call ack;
[(testUnit getVariable "fieldlink_radios_pendingAssignments" get "SR")=="SR_1","ACK cleared before replication"] call _check;
testTime=testTime+2;_r=[testUnit,testInventory] call allocate;
[_r select 0=="SR_1","ACK replication race reserved second ID"] call _check;
testInventory=["SR_1","SR"];testTime=testTime+2;_r=[testUnit,testInventory] call allocate;
[_r select 0=="SR_2" && {count fieldlink_radios_states==2},"observed delivery blocked second prototype"] call _check;
testSender=8;[testUnit,"allocateAck","SR_2",[]] call ack;
[(testUnit getVariable ["fieldlink_radios_lastAssignmentAck",""])=="SR_1","spoofed ACK"] call _check;testSender=7;
fieldlink_radios_states set ["SR_3",[]];fieldlink_radios_states set ["SR_4",[]];testInventory=["SR_2","SR"];testTime=testTime+2;_r=[testUnit,testInventory] call allocate;
[_r select 0=="" && {(_r select 2)!=""},"pool exhaustion silent"] call _check;
testItems=[];testInventory=["LR"];testTime=testTime+2;_r=[testUnit,testInventory] call allocate;
[(_r select 0)=="" && {(testBackpack getVariable ["fieldlink_radios_identity",""])=="LR_1"},"backpack assignment regression"] call _check;
testItemOp={params ["_op","_item"];if (_op in ["removeItem","unlinkItem"]) then {if (!testRemoveFail) then {testItems deleteAt (testItems find _item);};} else {if (!testFail || {_item=="SR"}) then {testItems pushBack _item;};};testInventory=+testItems;};
missionNamespace setVariable ["fieldlink_radios_completedAssignments",createHashMap];
testItems=["SR","SR"];testInventory=+testItems;testArsenal=true;["SR_1","SR"] call applyAssignment;
[testItems isEqualTo ["SR","SR"] && {testAcks isEqualTo []},"Arsenal reply mutated kit"] call _check;
testArsenal=false;testRemoveFail=true;["SR_1","SR"] call applyAssignment;
[testItems isEqualTo ["SR","SR"],"failed removal duplicated equipment"] call _check;
testRemoveFail=false;testFail=true;["SR_1","SR"] call applyAssignment;
[count testItems==2 && {({ _x=="SR" } count testItems)==2},"failed replacement lost prototype"] call _check;
testFail=false;["SR_1","SR"] call applyAssignment;
[({ _x=="SR_1" } count testItems)==1 && {count testItems==2},"replacement failed"] call _check;
["SR_1","SR"] call applyAssignment;[count testItems==2 && {"SR" in testItems},"duplicate reply consumed second prototype"] call _check;
testItems=["SR"];testInventory=+testItems;["SR_1","SR"] call applyAssignment;
[testItems isEqualTo ["SR"],"old reply recreated dropped radio"] call _check;
[(testAcks select (count testAcks-1)) isEqualTo ["allocateRetired","SR_1"],"stale completed identity still ACKed forever"] call _check;
fieldlink_radios_states=createHashMapFromArray [["SR_1",[]]];
testUnit setVariable ["fieldlink_radios_pendingAssignments",createHashMapFromArray [["SR","SR_1"]]];
testSender=8;[testUnit,"allocateRetired","SR_1",[]] call ack;
[(testUnit getVariable "fieldlink_radios_pendingAssignments" get "SR")=="SR_1","spoofed retirement accepted"] call _check;
testSender=7;testInventory=["SR","SR_1"];[testUnit,"allocateRetired","SR_1",[]] call ack;
[(testUnit getVariable "fieldlink_radios_pendingAssignments" get "SR")=="SR_1","retired identity still present on server"] call _check;
testInventory=["SR"];[testUnit,"allocateRetired","SR_1",[]] call ack;
[count (testUnit getVariable "fieldlink_radios_pendingAssignments")==0 && {"SR_1" in fieldlink_radios_states},"stale reservation not released or identity recycled"] call _check;
testTime=testTime+2;private _fresh=[testUnit,testInventory] call allocate;
[_fresh select 0=="SR_2","replacement did not reserve fresh identity"] call _check;
[testUnit,"allocateRetired","SR_1",[]] call ack;
[(testUnit getVariable "fieldlink_radios_pendingAssignments" get "SR")=="SR_2","late retirement cleared fresh reservation"] call _check;
["SR_2","SR"] call applyAssignment;
[testItems isEqualTo ["SR_2"],"fresh identity did not equip after stale retirement"] call _check;

[testLogs isEqualTo [],"debug-off emitted logging"] call _check;
testDebug=true;[testUnit,"login",[]] call tablet;
[count testReplies==1 && {((testReplies select 0 select 1) find "server cannot see")>=0},"missing tablet silent"] call _check;
[testLogs isNotEqualTo [],"missing tablet debug absent"] call _check;
testTabletItems=["fieldlink_tablet"];[testUnit,"login",[]] call tablet;
[((testReplies select 1 select 1) find "EMP")>=0,"disabled tablet explanation"] call _check;
testAlive=false;[testUnit,"login",[]] call tablet;
[((testReplies select 2 select 1) find "not alive")>=0,"dead login explanation"] call _check;
testAlive=true;testAvailable="fieldlink_tablet";[testUnit,"login",[]] call tablet;
[count testReplies==3,"valid tablet rejected"] call _check;
testAvailable="";testSender=8;[testUnit,"login",[]] call tablet;
[count testReplies==3,"unauthenticated response"] call _check;
testSender=7;[testUnit,"sync",[]] call tablet;
[count testReplies==3,"periodic sync spammed login error"] call _check;
fieldlink_fnc_radios_assignmentApply={testAcks pushBack _this;};
private _before=count testAcks;testSender=2;
["SR_3",[],"SR","",[0,[]],"",testOther] call radioResponse;
[count testAcks==_before,"old character received assignment"] call _check;
["SR_3",[],"SR","",[0,[]],"",testUnit] call radioResponse;
[count testAcks==_before+1,"current character response rejected"] call _check;
testSender=9;["SR_3",[],"SR","",[0,[]],"",testUnit] call radioResponse;
[count testAcks==_before+1,"nonserver assignment reply accepted"] call _check;
testRemote=false;private _before=count testAcks;
["SR_3",[],"SR","",[0,[]],"",testUnit] call radioResponse;
[count testAcks==_before+1,"local hosted reply rejected"] call _check;
diag_log format ["PASS: %1 assignment/login checks",_n];
'''
Path('work/test-assignment-login.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-assignment-login.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
