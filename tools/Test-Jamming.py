"""Exercise production scheduled jamming worker with engine/extension shims."""
from pathlib import Path
import re, subprocess
s=Path('addons/jamming/functions/fnc_propagation.sqf').read_text().split('\n',1)[1]
s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
s=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',s)
s=re.sub(r'FIELDLINK_VAR\((\w+),(\w+)\)',r'fieldlink_\1_\2',s)
s=s.replace('FIELDLINK_EXTENSION callExtension "jamming_paths"','"[requests]"').replace('parseSimpleArray _raw','testRequests')
s=s.replace('FIELDLINK_EXTENSION callExtension format','call testBridge format').replace('call testBridge format [','[format [')
s=s.replace('_loss select 1];','_loss select 1]] call testBridge;')
s=s.replace('uiSleep 0.01;','testYields=testYields+1;').replace('isServer','testServer').replace('canSuspend','testScheduled').replace('is3DEN','testEden')
program='worker={'+s+'};\n'+r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
testServer=true;testScheduled=true;testEden=false;testYields=0;testCalls=0;testCommands=[];testListeners=[];
private _jam="Land_HelipadEmpty_F" createVehicle [0,0,0];
private _unit="Land_HelipadEmpty_F" createVehicle [0,0,0];
fieldlink_jamming_registry=createHashMapFromArray [[1,_jam]];
fieldlink_voice_sessions=createHashMapFromArray [["101",_unit]];
fieldlink_radios_vehicleReceivers=createHashMapFromArray [["6000001",[_unit,""]]];
fieldlink_radios_towerObjects=createHashMapFromArray [["10000001",_unit]];
fieldlink_radios_terrainCoefficient=20;fieldlink_radios_buildingLoss=150;fieldlink_radios_woodlandLoss=100;
fieldlink_radios_frequencyStrength=1;fieldlink_radios_antennaStrength=1;
fieldlink_fnc_radios_pathLoss={testCalls=testCalls+1;testListeners pushBack (_this select 3);[100,200]};
testBridge={testCommands pushBack (_this select 0);};
testRequests=[[1,"101",[0,0,1],[100,0,1]],[1,"6000001",[0,0,1],[100,0,1]],[1,"10000001",[0,0,1],[100,0,1]],[1,"101",[0,0,1],[100,0,1]],[1,"101",[0,0,1],[100,0,1]]];
call worker;
[testCalls==4 && {testYields==4},"four scheduled probes maximum"] call _check;
[(testListeners find objNull)==-1,"unit, physical radio and tower lookup"] call _check;
[((testCommands select 1) find "jamming_path 1 6000001 ")==0,"receiver ID is not scientific notation"] call _check;
[((testCommands select 0) find "100 200")>0,"frequency loss pair reaches native bridge"] call _check;
testServer=false;call worker;[testCalls==4,"client must not probe"] call _check;
testServer=true;testScheduled=false;call worker;[testCalls==4,"unscheduled guard"] call _check;
testScheduled=true;testEden=true;call worker;[testCalls==4,"editor guard"] call _check;
testEden=false;fieldlink_jamming_registry=createHashMap;call worker;[testCalls==4,"deleted source skipped"] call _check;
diag_log format ["PASS: %1 scheduled jamming checks",_n];
'''
Path('work/test-jamming.sqf').write_text(program)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-jamming.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
if r.returncode or 'PASS: 8' not in out or '[ERR]' in out: raise SystemExit(1)
