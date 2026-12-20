# Recurring mission-wide discovery must not return to the placed-radio update.
"""Run production profile and handset authority code with explicit engine/network shims."""
from pathlib import Path
import re
import subprocess

def source(name):
    code = Path(f'addons/radios/functions/fnc_{name}.sqf').read_text().split('\n', 1)[1]
    code = re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)', r'fieldlink_fnc_\1_\2', code)
    for key,value in {"FIELDLINK_SR_MIN_CHANNEL":"1000","FIELDLINK_RADIO_MIN_CHANNEL":"300","FIELDLINK_RADIO_MAX_CHANNEL":"5120","FIELDLINK_LR_MAX_CHANNEL":"999"}.items():
        code=code.replace(key,value)
    code = re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)', r'"fieldlink_\1_\2"', code)
    return code

profile = source('worldProfile')
server = source('handsetServer').replace(',true];','];')
server = server.replace('FIELDLINK_EXTENSION callExtension format','testCommands pushBack format')
for a, b in {
    'isServer':'true', 'isPlayer _unit':'true', 'isRemoteExecuted':'testRemote',
    'hasInterface':'true', '_unit == player':'true', 'local _unit':'true',
    'remoteExecutedOwner':'testSender', 'owner _unit':'testOwner',
    'alive _unit':'testAlive', 'lifeState _unit':'testLife',
    'objectParent _unit':'testVehicle', 'allPlayers':'testPlayers',
    'alive _object':'testCarrierAlive', '_object isKindOf "CAManBase"':'testCarrier',
    '_unit distance _object':'testDistance', 'netId _unit':'"tester"',
}.items():
    server = server.replace(a, b)
s = 'fieldlink_fnc_main_rptLog={};testCommands=[];\n'
for name in ['formatChannel','presetValidate','worldNetRows']:
    s += 'fieldlink_fnc_radios_'+name+'={'+source(name)+'};\n'
s += 'profile={'+profile+'};\nserver={'+server+'};\n'
s += 'handsetArgs={'+source('handsetActions').split('if (_mode ==')[0].replace('player','objNull')+'[_mode,_target,_person]};\n'
actions=source('handsetActions')
actions=re.sub(r'FIELDLINK_QFUNC\((\w+),(\w+)\)',r'"fieldlink_fnc_\1_\2"',actions)
registration=actions[actions.index(' private _root ='):actions.index('};\nprivate _near')]
s+='registerActions={'+registration+'};\n'
resolver=Path('addons/voice/functions/fnc_updateOcclusion.sqf').read_text()
resolver=resolver[resolver.index('    if (isNull _source && {!_debug})'):resolver.index('    private _listeners')]
resolver=re.sub(r'nearestObjects \[[^;]+;', 'testObjects;', resolver)
s+='resolveEmitter={params ["_emitter"];private _source=objNull;private _debug=false;'+resolver+';_source};\n'
register=source('worldRegister').replace('isServer','testServer').replace('is3DEN','testEden').replace('_object isKindOf "fieldlink_radio_station"','testStation')
s+='registerStation={'+register+'};\n'
# Run the production discovery/bridge path with engine queries substituted explicitly.
tick=source('worldTick')
tick=re.sub(r'FIELDLINK_VAR\((\w+),(\w+)\)',r'fieldlink_\1_\2',tick)
tick=tick.replace('FIELDLINK_LR_BASE','"lr"')
tick=tick.replace('FIELDLINK_EXTENSION callExtension format','testCommands pushBack format')
for a,b in {
 'isServer':'true','is3DEN':'false','allPlayers':'[]','allUnits':'[]','allDeadMen':'[]',
 '_object isKindOf "fieldlink_radio_station"':'true','_object isKindOf "CAManBase"':'false',
 'itemCargo _object':'[]','damage _object':'testDamage','alive _object':'false',
 'netId (_cabin select 0)':'"0:0"','netId _object':'"station"','getPosASL _object':'[0,0,0]',
 'boundingBoxReal _object':'[[0,0,0],[1,1,1]]',
}.items(): tick=tick.replace(a,b)
tick=re.sub(r'allMissionObjects "[^"]+"','[]',tick)
tick=tick.replace('getText (configOf _object >> "fieldlink_radioClass")','"lr"')
tick=tick.replace('getNumber (configFile >> "CfgWeapons" >> _class >> "fieldlink_radios_item")','1')
tick=tick.replace('getText (configFile >> "CfgWeapons" >> _class >> "displayName")','"LR station"')
tick=re.sub(r'AGLToASL \(_object modelToWorldVisual [^;]+','[0,0,0.5]',tick)
tick=tick.replace('parseSimpleArray (_object getVariable ["fieldlink_worldPlan","[]"])','[30,30.1,[],0,[]]') # SQF-VM does not implement the engine parser.
tick=tick.replace(',true];','];')
tick=tick.replace('if (!(_x in _found)) then {','private _y = fieldlink_radios_world get _x; if (!(_x in _found)) then {').replace('forEach fieldlink_radios_world;','forEach (keys fieldlink_radios_world);') # Equivalent hashmap iteration for this VM.
s+='worldTick={'+tick+'};\n'
stationActions=actions[actions.index('private _stations = nearestObjects'):actions.index('if (!isNil "ace_interact_menu_fnc_createAction") exitWith')]
stationActions=re.sub(r'nearestObjects \[[^;]+;', 'testStations;',stationActions)
stationActions=stationActions.replace('alive _player','testAlive').replace('damage _target','testDamage').replace('objectParent _player','testVehicle')
stationActions=stationActions.replace('_station addAction','[_station] call testScroll; testScrollId =').replace(' _station setVariable',' _station setVariable')
s+='bindStations={'+stationActions+'};\n'
assert 'fieldlink_radios_worldDiscovery' not in source('init')
assert source('init').count('[] spawn fieldlink_fnc_radios_worldDiscover') == 1
discover=source('worldDiscover').replace('isServer','testServer').replace('is3DEN','testEden').replace('canSuspend','testScheduled')
discover=re.sub(r'_object isKindOf "[^"]+"','testTrackable',discover)
discover=discover.replace('allMissionObjects _x','([_x] call testDiscover)').replace('uiSleep 0.001;','testYields=testYields+1;')
discover=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',discover)
s+='discover={'+discover+'};\n'
s += r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
[(([[],42] call handsetArgs) select 0)=="tick","PFH argument tuple uses tick"] call _check;
[(([] call handsetArgs) select 0)=="tick","explicit timer tick"] call _check;
[(( ["children",objNull,objNull] call handsetArgs) select 0)=="children","ACE child action mode preserved"] call _check;
private _raw=[["Command","50","0123","51","9876"],["Squad","111","","111.1",""],["Single","60","0007"],["","","","",""],["Bad","nonsense",""]];
private _lr=[1,_raw] call fieldlink_fnc_radios_worldNetRows;
[count _lr==2,"net plan filters band and invalid rows"] call _check;
[(_lr select 0) isEqualTo ["Command",50,51,"0123","9876"],"paired net plan conversion and codes"] call _check;
[(_lr select 1) isEqualTo ["Single",60,60,"0007","0007"],"single frequency uses same PRI/ADD"] call _check;
[count ([0,_raw+_raw] call fieldlink_fnc_radios_worldNetRows)==1,"SR filtering and exact duplicate suppression"] call _check;
private _secure=[1,30,30.1,_lr,1,[1,2]] call profile;
[(_secure select 0 select [0,6]) isEqualTo [500,510,true,"0123",true,"9876"],"fixed default retains both protection codes"] call _check;
[(_secure select 1) isEqualTo [[500,123,1],[600,7,1]],"monitor retains PRI code including leading zero"] call _check;
[([1,30,30.1,[["Bad",50,51,"ab12",""]],1,[]] call profile) isEqualTo [],"invalid protection rejected"] call _check;
private _p=[0,111,111.1,[["Squad",120,120.1],["Command",130,130.1]],2,[1,2,1]] call profile;
[(_p select 0 select [0,2]) isEqualTo [1300,1301],"default channel tuning"] call _check;
[(_p select 1) isEqualTo [[1200,-1,0],[1300,-1,0]],"monitor only PRI, deduplicated"] call _check;
[(_p select 0 select 9),"speaker on"] call _check;
[([1,30,99.9,[],0,[]] call profile) isNotEqualTo [],"LR boundaries"] call _check;
[([0,100,512,[],0,[]] call profile) isNotEqualTo [],"SR boundaries"] call _check;
{
 [(_x call profile) isEqualTo [],"invalid profile "+str _x] call _check;
} forEach [[0,99,110,[],0,[]],[1,100,50,[],0,[]],[0,"111",111,[],0,[]],[0,111,111,[],1,[]],[0,111,111,[],0,[1]],[0,111,111,[["bad",90,111]],0,[]],[0,111,111,[["short",111]],0,[]],[0,111,111,[["ok",111,111.1]],0,[1.5]]];
private _u="Land_HelipadEmpty_F" createVehicle [0,0,0];private _radio="Land_HelipadEmpty_F" createVehicle [0,0,0];
private _other="Land_HelipadEmpty_F" createVehicle [0,0,0];
fieldlink_radios_world=createHashMapFromArray [["radio",[_radio,"lr",[500,501,false,"0000",false,"0000",7,0,0,true],[],6000001,1]]];
testRemote=true;testSender=12;testOwner=12;testAlive=true;testLife="HEALTHY";testVehicle=objNull;testPlayers=[_u,_other];testCarrier=true;testCarrierAlive=true;testDistance=2;
[_u,"take","radio"] call server;
[count (_u getVariable ["fieldlink_handset",[]])==7,"authorized pickup"] call _check;
[(testCommands findIf {(_x find " 0 0 6000001")>0})>=0,"handset native binding uses full decimal peer ID"] call _check;
[_u,"release"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"release"] call _check;
testSender=13;[_u,"take","radio"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"spoofed owner rejected"] call _check;testSender=12;
testDistance=4;[_u,"take","radio"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"remote pickup rejected"] call _check;testDistance=2;
testAlive=false;[_u,"take","radio"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"dead caller rejected"] call _check;testAlive=true;
_u setVariable ["ACE_isUnconscious",true];[_u,"take","radio"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"unconscious caller rejected"] call _check;_u setVariable ["ACE_isUnconscious",false];
_other setVariable ["fieldlink_handset",["radio"]];[_u,"take","radio"] call server;[(_u getVariable ["fieldlink_handset",[]]) isEqualTo [],"occupied handset rejected"] call _check;_other setVariable ["fieldlink_handset",[]];
testCarrierAlive=false;[_u,"take","radio"] call server;[count (_u getVariable ["fieldlink_handset",[]])==7,"dead RTO remains usable"] call _check;
testRegistrations=[];
ace_interact_menu_fnc_createAction={_this};
ace_interact_menu_fnc_addActionToClass={testRegistrations pushBack _this;};
call registerActions;
private _propActions=testRegistrations select {(_x select 0)!="CAManBase"};
[count _propActions==4,"all prop handset classes registered"] call _check;
[(_propActions findIf {(_x select 2) isNotEqualTo []})<0,"prop roots do not require missing ACE_MainActions"] call _check;
private _personActions=testRegistrations select {(_x select 0)=="CAManBase"};
[((_personActions select 0) select 2) isEqualTo ["ACE_MainActions"],"person interaction parent retained"] call _check;
[((_personActions select 1) select 2) isEqualTo ["ACE_SelfActions"],"hangup self-action retained"] call _check;
private _entries=[["placed:1","LR station",1,"6000001"],["other","SR",0,"6000002"]];
testObjects=[_radio];_radio setVariable ["fieldlink_worldEntries",_entries];
[(["6000001"] call resolveEmitter) isEqualTo _radio,"physical LR resolves its obstruction-ignore object"] call _check;
[isNull (["99999"] call resolveEmitter),"unknown emitter does not resolve unrelated radio"] call _check;
_radio setVariable ["fieldlink_worldEntries",[["old","LR",1]]];
[isNull (["6000001"] call resolveEmitter),"old metadata safely remains unresolved"] call _check;
testServer=true;testEden=false;testStation=true;
[_radio] call registerStation;[_radio] call registerStation;
[count fieldlink_radios_worldStations==1,"station init idempotent"] call _check;
testEden=true;[!([_other] call registerStation),"Eden preview excluded"] call _check;testEden=false;
testServer=false;[!([_other] call registerStation),"client cannot register"] call _check;testServer=true;
testStation=false;[!([_other] call registerStation),"unrelated props rejected"] call _check;testStation=true;
fieldlink_radios_world=createHashMap;fieldlink_radios_states=createHashMap;fieldlink_radios_vehicleReceivers=createHashMap;fieldlink_radios_worldNext=6000000;
fieldlink_fnc_radios_base={"lr"};fieldlink_fnc_radios_defaults={[300,301,false,"0000",false,"0000",7,0,0,false]};fieldlink_fnc_radios_range={20000};fieldlink_fnc_radios_maxChannel={999};fieldlink_fnc_voice_vehicleProfile={[objNull,0,false]};fieldlink_fnc_radios_worldProfile=profile;
_radio setVariable ["fieldlink_worldPlan","[30,30.1,[],0,[]]"];testDamage=0;testCommands=[];
call worldTick;
[count fieldlink_radios_world==1,"undamaged station registers even when alive is false"] call _check;
private _record=fieldlink_radios_world get "placed:station";
[(_record select 2 select [0,2]) isEqualTo [300,301],"placed attributes tune LR 30 and 30.1"] call _check;
[(_record select 2 select 9),"placed station speaker starts enabled"] call _check;
[(testCommands findIf {(_x find "field_radio 6000000 - 0 0 0.5 1 0 0 300 -1 301 -1") == 0})>=0,"bridge receives physical speaker with both frequencies"] call _check;
["radio_scan_peer 6000000 0 " in testCommands,"scan native command uses full decimal peer ID"] call _check;
[count (_radio getVariable ["fieldlink_worldEntries",[]])==1,"station publishes handset entry"] call _check;
call worldTick;
[(fieldlink_radios_world get "placed:station" select 4)==6000000,"station peer survives repeated ticks"] call _check;
testDamage=1;testCommands=[];call worldTick;
[count fieldlink_radios_world==0 && {"revoke 6000000" in testCommands},"destroyed station revoked"] call _check;
testStations=[_radio];testObjectActions=[];testScrollCount=0;
ace_interact_menu_fnc_addActionToObject={testObjectActions pushBack _this;};testScroll={testScrollCount=testScrollCount+1;};
call bindStations;call bindStations;
[count testObjectActions==1 && {testScrollCount==1},"station actions bind once per local object"] call _check;
private _stationAction=(testObjectActions select 0) select 3;
[(_stationAction select 1)=="Pick up radio handset" && {((testObjectActions select 0) select 2) isEqualTo []},"station has direct top-level action"] call _check;
_radio setVariable ["fieldlink_worldEntries",[]];
private _target=_radio;private _player=_u;_u setVariable ["fieldlink_handset",[]];testDamage=0;testAlive=true;testVehicle=objNull;
[call (_stationAction select 4),"station action available without server metadata"] call _check;
testDamage=1;[!(call (_stationAction select 4)),"destroyed station action hidden"] call _check;testDamage=0;
testVehicle=_other;[!(call (_stationAction select 4)),"mounted player action hidden"] call _check;testVehicle=objNull;
_u setVariable ["fieldlink_handset",["busy"]];[!(call (_stationAction select 4)),"already connected player cannot pick up again"] call _check;_u setVariable ["fieldlink_handset",[]];
testScheduled=false;testTrackable=true;testServer=true;testEden=false;fieldlink_radios_worldObjects=[];
[_radio] call discover;[_radio] call discover;
[count fieldlink_radios_worldObjects==1,"creation event tracking is idempotent"] call _check;
testTrackable=false;[_other] call discover;[count fieldlink_radios_worldObjects==1,"unrelated objects ignored"] call _check;
testQueries=[];testYields=0;testDiscover={params ["_class"];testQueries pushBack _class;[_other]};
[] call discover;[testQueries isEqualTo [],"unscheduled callers cannot run broad discovery"] call _check;
testScheduled=true;[] call discover;
[count testQueries==5 && {testYields==5},"recovery discovery yields between five queries"] call _check;
[count fieldlink_radios_worldObjects==2,"recovery merges created objects without duplicates"] call _check;
deleteVehicle _radio;[] call discover;[count fieldlink_radios_worldObjects==1,"recovery prunes deleted objects"] call _check;
diag_log format ["PASS: %1 world-radio profile, handset authority and ACE registration checks",_n];
'''
assert 'allMissionObjects' not in source('worldTick'), 'Broad discovery must stay out of the audio update'
config=Path('addons/radios/config.cpp').read_text()
station_config=config[config.index('class fieldlink_radio_station:'):config.index(' class Logic;',config.index('class fieldlink_radio_station:'))]
assert 'class EventHandlers' not in station_config, 'Preserve inherited CBA init handlers'
s='fieldlink_fnc_main_empDisabled={false};\n'+s
Path('work/test-world-radios.sqf').write_text(s)
r = subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-world-radios.sqf'], capture_output=True,text=True)
out = r.stdout+r.stderr
print('\n'.join(l for l in out.splitlines() if 'PASS:' in l or '[ERR]' in l))
assert 'PASS:' in out and '[ERR]' not in out, out
