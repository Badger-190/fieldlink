"""Run production seat policy and server request validation with explicit engine shims."""
from pathlib import Path
import re, subprocess

def source(name):
    s=Path(f'addons/voice/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    s=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
    s=s.replace('FIELDLINK_CABIN_ARMOR','2').replace('owner _unit','testOwner').replace('serverTime','testTime')
    return s
profile=source('intercomProfile').replace('fullCrew _vehicle','testSeats').replace('objectParent _unit','testParent')
server=source('intercomServer').replace(',true];','];')
for a,b in {'isServer':'true','isPlayer _unit':'true','isRemoteExecuted':'testRemote','hasInterface':'false','remoteExecutedOwner':'testSender','alive _unit':'testAlive','netId _unit':'"test"'}.items(): server=server.replace(a,b)
s='fieldlink_fnc_voice_intercomProfile={'+profile+'};\nserver={'+server+'};\n'
dispatch=source('intercomInput').split('\n{\n if (!(_x getVariable')[0].replace('disableSerialization;','').replace('displayNull','objNull').replace('FIELDLINK_NAME','"Fieldlink"')
matcher=Path('addons/radios/functions/fnc_pttKeyMatch.sqf').read_text().split('\n',1)[1]
for k,v in {'LSHIFT':42,'RSHIFT':54,'LCTRL':29,'RCTRL':157,'LALT':56,'RALT':184}.items(): matcher=matcher.replace('FIELDLINK_KEY_'+k,str(v))
s+='input={'+dispatch+'};\nfieldlink_fnc_radios_pttKeyMatch={'+matcher+'};\n'
client=source('intercomClient')
registration=client[client.index('  {\n   _x params'):client.index('\n };\n} else')]
registration=registration.replace('objectParent _player','testParent').replace('alive _player','testAlive')
s+='registerVehicleActions={'+registration+'};\n'
s+='fieldlink_fnc_main_empDisabled={false};\n'
s+=r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _u="Land_HelipadEmpty_F" createVehicle [0,0,0];private _v="Land_HelipadEmpty_F" createVehicle [0,0,0];
testVehicle=_v;testCabin=2;testOwner=7;testSender=7;testRemote=true;testTime=10;testAlive=true;testParent=_v;
testSeats=[[_u,"driver",-1,[],false]];
fieldlink_fnc_voice_infantryPhoneProfile={[testVehicle,testCabin,false]};
fieldlink_fnc_voice_communication={[true,true,true,true]};fieldlink_fnc_main_rptLog={};
private _r=[_u] call fieldlink_fnc_voice_intercomProfile;
[_r isEqualTo [0,true,false,1,false],"driver joins crew"] call _check;
testSeats=[[_u,"cargo",0,[],false]];[([_u] call fieldlink_fnc_voice_intercomProfile select 0)==1,"cargo joins passengers"] call _check;
testSeats=[[_u,"turret",0,[0],true]];[([_u] call fieldlink_fnc_voice_intercomProfile select 0)==1,"FFV passenger seat"] call _check;
testSeats=[[_u,"turret",0,[0],false]];[([_u] call fieldlink_fnc_voice_intercomProfile select 0)==0,"gunner joins crew"] call _check;
testParent=objNull;[([_u] call fieldlink_fnc_voice_intercomProfile) isEqualTo [0,true,false,1,true],"phone crew membership"] call _check;
[_u,true,true] call server;[([_u] call fieldlink_fnc_voice_intercomProfile select 2),"authorized all-call"] call _check;
testTime=11;[!([_u] call fieldlink_fnc_voice_intercomProfile select 2),"stale all-call expires"] call _check;
[_u,false,false] call server;[!([_u] call fieldlink_fnc_voice_intercomProfile select 1),"disconnect"] call _check;
testSender=8;[_u,true,true] call server;[!([_u] call fieldlink_fnc_voice_intercomProfile select 1),"spoofed sender rejected"] call _check;
testOwner=9;[([_u] call fieldlink_fnc_voice_intercomProfile select 1),"ownership change resets state"] call _check;
testCabin=1;[!([_u] call fieldlink_fnc_voice_intercomProfile select 1),"ordinary car has no intercom"] call _check;
fieldlink_fnc_voice_intercomClient={params ["_mode","_value"];testHeld=_value;};
CBA_fnc_getKeybind={[0,0,0,0,0,0,0,0,[[57,[true,true,false]]]]};
testHeld=false;["down",[objNull,57,true,true,false]] call input;
[testHeld,"rebound input press"] call _check;
["up",[objNull,57,false,false,false]] call input;[!testHeld,"physical release after modifiers change"] call _check;
["down",[objNull,57,true,true,false]] call input;["unload",[objNull]] call input;[!testHeld,"display close releases"] call _check;
["down",[objNull,58,true,true,false]] call input;[!testHeld,"unrelated key ignored"] call _check;
testRegistrations=[];ace_interact_menu_fnc_createAction={_this};ace_interact_menu_fnc_addActionToClass={testRegistrations pushBack _this;};
call registerVehicleActions;
[count testRegistrations==12,"four actions on three vehicle families"] call _check;
[(testRegistrations findIf {(_x select 1)!=0 || {(_x select 0)=="CAManBase"}})<0,"vehicle interactions only"] call _check;
private _disconnect=(testRegistrations select 0) select 3;private _connect=(testRegistrations select 3) select 3;
testParent=_v;testCabin=2;testAlive=true;fieldlink_intercomConnected=true;
[([_v,_u,"disconnect"] call (_disconnect select 4)) && {!([_v,_u,"connect"] call (_connect select 4))},"connected headset offers disconnect only"] call _check;
fieldlink_intercomConnected=false;
[([_v,_u,"connect"] call (_connect select 4)) && {!([_v,_u,"disconnect"] call (_disconnect select 4))},"disconnected headset offers connect only"] call _check;
[!([_u,_u,"connect"] call (_connect select 4)),"cannot control another vehicle"] call _check;
diag_log format ["PASS: %1 intercom seat, request and expiry checks",_n];
'''
Path('work/test-intercom.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-intercom.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print('\n'.join(l for l in out.splitlines() if 'PASS:' in l or '[ERR]' in l))
assert 'PASS:' in out and '[ERR]' not in out,out
