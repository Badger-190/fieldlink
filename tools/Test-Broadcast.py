"""Production station validation and authority with explicit engine shims."""
from pathlib import Path
import re,subprocess

def src(n):
 s=Path(f'addons/{"main" if n in ["timing","frameTiming"] else "broadcast"}/functions/fnc_{n}.sqf').read_text().split('\n',1)[1]
 return re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',s)
s=src('server')
for old,new in {'isServer':'true','hasInterface':'testInterface','isRemoteExecuted':'testRemote','isPlayer _unit':'true','remoteExecutedOwner':'testSender','owner _unit':'7','getAssignedCuratorLogic _unit':'objNull','getAssignedCuratorLogic _operator':'objNull','serverTime':'testTime','allPlayers':'[unit,other]','getPlayerUID _unit':'"user"','netId _object':'"station"','_object isKindOf "RuggedTerminal_01_communications_hub_F"':'_object == station','remoteExecCall [FIELDLINK_QFUNC(broadcast,response),7]':'call reply','FIELDLINK_EXTENSION callExtension "broadcast count"':'"3"','FIELDLINK_EXTENSION callExtension "broadcast refresh"':'"OK"'}.items():s=s.replace(old,new)
s=re.sub(r'\bplayer\b','testPlayer',s)
s=re.sub(r'FIELDLINK_EXTENSION callExtension format \["broadcast indices %1",[^\]]+\]', '"[0,1,2]"',s)
s=re.sub(r'FIELDLINK_EXTENSION callExtension format \["broadcast list %1",[^\]]+\]', "'[''A'',''B'',''C'']'",s)
s=s.replace('FIELDLINK_EXTENSION callExtension format ["broadcast_tune %1 0 0",_object getVariable ["fieldlink_speaker_id",0]]','"OK"').replace(',true];','];')
s=s.replace('setVariable ["fieldlink_broadcast_loaded"];','setVariable ["fieldlink_broadcast_loaded",true];')
s=s.replace('name _operator','"Operator"').replace('parseSimpleArray','call compile') # Trusted fixed test literals only; production parser is unchanged.
s=s.replace('_unit distance _object','testDistance').replace('vehicle _unit','_unit')
program='fieldlink_fnc_broadcast_profile={'+src('profile')+'};\nfieldlink_fnc_broadcast_advance={'+src('advance')+'};\nserver={'+s+'};\n'
# ACE and engine registration shims record production bind behavior.
bind=src('bind').replace('_object addAction [', '[_object, [').replace(',5];', ',5]] call testAddAction;')
program+='bind={'+bind+'};\n'
response=src('response').replace('disableSerialization;','').replace('hasInterface','testInterface').replace('isServer','testHosted').replace('isRemoteExecuted','testRemote').replace('remoteExecutedOwner','testSender').replace('displayNull','objNull')
response=response.replace('uiNamespace getVariable ["fieldlink_broadcast_display",objNull]','testDisplay').replace('["refresh",_d] call fieldlink_fnc_broadcast_ui;','uiRefreshes=uiRefreshes+1;')
program+='response={'+response+'};\n'
# Exercise the actual creation-event callback and registration function with engine shims.
init=src('init');tick=src('tick')
assert 'allMissionObjects' not in tick and 'fieldlink_broadcast_nextScan' not in init+tick
assert init.count('allMissionObjects')==1
created=re.search(r'addMissionEventHandler \["EntityCreated",\{(.*?)\}\];',init,re.S).group(1)
created=created.replace('_object isKindOf "RuggedTerminal_01_communications_hub_F"','_object getVariable ["isHub",false]')
register=src('register').replace('isServer','true').replace('_object isKindOf "RuggedTerminal_01_communications_hub_F"','_object getVariable ["isHub",false]').replace('publicVariable "fieldlink_broadcast_stations";','').replace(',true];','];').replace('netId _object','"station"')
program+='created={'+created+'};realRegister={'+register+'};\n'
timing=src('timing').replace('FIELDLINK_QVAR(main,rptDebug)','"debugTiming"').replace('diag_tickTime','testClock').replace('diag_frameNo','0').replace('isServer','true')
program+='timing={'+timing+'};\n'
frame=src('frameTiming').replace('FIELDLINK_QVAR(main,rptDebug)','"debugTiming"').replace('diag_tickTime','testClock').replace('diag_frameNo','0').replace('diag_fps','60').replace('isGameFocused','true').replace('isServer','true')
program+='frameTiming={'+frame+'};\n'



program+='scan={'+src('scan')+'};\n'
ui=src('ui')
assert '_receiver && {_mode == "scan"}' in ui and 'forEach fieldlink_broadcast_stations' not in ui
assert 'nearestObjects' not in tick
diagnostics=src('diagnostics').replace('"fieldlink_main_rptDebug"','"debugAudio"').replace('diag_tickTime','testClock').replace('isServer','testHosted').replace('hasInterface','testInterface').replace('parseSimpleArray','call compile')
diagnostics=diagnostics.replace('FIELDLINK_EXTENSION callExtension "broadcast diagnostics"','(call testSenderStats)').replace('FIELDLINK_EXTENSION callExtension "music diagnostics"','(call testReceiverStats)')
program+='diagnostics={'+diagnostics+'};\n'
program+=r'''
try {
private _n=0;private _check={params ["_ok","_label"];if (!_ok) then {throw _label;};_n=_n+1;};
private _seen=[];private _played=[];private _current=0;
for "_i" from 0 to 5 do {_played pushBack _current;private _next=[6,_current,_seen,true,false] call fieldlink_fnc_broadcast_advance;_current=_next select 0;_seen=_next select 1;};
[count (_played arrayIntersect _played)==6 && {_current == -1},"shuffle repeated or failed to finish"] call _check;
{_x params ["_args","_expected"];[([_args select 0,_args select 1,_args select 2,_args select 3,_args select 4,_args select 5] call fieldlink_fnc_broadcast_advance) select 0==_expected,"queue boundary incorrect"] call _check;} forEach [
 [[0,0,[],false,false,false],-1],[[2,0,[],false,false,false],1],[[2,1,[],false,false,false],-1],[[2,1,[],false,true,false],0],[[2,1,[],false,false,true],0],[[1,0,[],true,true,false],0],[[1,0,[],true,false,false],-1]
];
{[([_x] call fieldlink_fnc_broadcast_profile) isEqualTo [],"invalid profile accepted"] call _check;} forEach [[],["",100,5000,false,true],["Station",87,5000,false,true],["Station",109,5000,false,true],["Station",100,99,false,true],["Station",100,100001,false,true],["Station",100,5000,1,true]];
private _p=[["Station",99.94,5000,false,true]] call fieldlink_fnc_broadcast_profile;
[_p select 1==99.9 && {!(_p select 3)},"frequency precision or Arcade default"] call _check;
unit="Land_HelipadEmpty_F" createVehicle [0,0,0];other="Land_HelipadEmpty_F" createVehicle [1,0,0];station="Land_HelipadEmpty_F" createVehicle [0,0,0];receiver="Land_HelipadEmpty_F" createVehicle [0,0,0];
fieldlink_broadcast_stations=[station];fieldlink_speaker_objects=[receiver];testRemote=true;testSender=7;testTime=10;replies=[];testDisabled=false;testDistance=0;testInterface=false;testPlayer=unit;fieldlink_fnc_broadcast_response={replies pushBack _this;};
fieldlink_fnc_broadcast_register={};fieldlink_fnc_main_timing={};fieldlink_fnc_main_empDisabled={testDisabled};fieldlink_fnc_main_rptLog={};fieldlink_fnc_speaker_controller={unit};reply={replies pushBack _this;};
[unit,station,"claim"] call server;
[(station getVariable "fieldlink_broadcast_operator")==unit,"claim failed"] call _check;
[other,station,"claim"] call server;
[(station getVariable "fieldlink_broadcast_operator")==unit,"second operator stole station"] call _check;
[unit,station,"configure",["Public",100,5000,false,true]] call server;
[(station getVariable "fieldlink_broadcast_profile") select 0=="Public","configuration rejected"] call _check;
testTime=testTime+1;[unit,station,"enqueue",0] call server;
[count (station getVariable "fieldlink_broadcast_queue")==1,"queue append failed"] call _check;
testTime=testTime+1;[other,station,"enqueue",1] call server;
[count (station getVariable "fieldlink_broadcast_queue")==1,"nonoperator queued music"] call _check;
[unit,station,"enqueue",999] call server;
[count (station getVariable "fieldlink_broadcast_queue")==1,"unknown track queued"] call _check;
testTime=testTime+1;[unit,station,"claim"] call server;[unit,station,"play"] call server;
[station getVariable "fieldlink_broadcast_playing","play rejected"] call _check;
[unit,station,"release"] call server;
[isNull (station getVariable "fieldlink_broadcast_operator") && {station getVariable "fieldlink_broadcast_playing"},"release stopped unattended playback"] call _check;
[other,station,"claim"] call server;
[(station getVariable "fieldlink_broadcast_operator")==other,"released station unavailable"] call _check;
testTime=testTime+4;[unit,station,"claim"] call server;
[(station getVariable "fieldlink_broadcast_operator")==unit,"expired operator lease not released"] call _check;
testSender=8;private _before=count replies;[unit,station,"pause"] call server;
[count replies==_before && {station getVariable "fieldlink_broadcast_playing"},"spoofed request changed playback"] call _check;
testSender=7;testDisabled=true;[unit,station,"pause"] call server;
[station getVariable "fieldlink_broadcast_playing","EMP did not deny control"] call _check;
testDisabled=false;testTime=testTime+1;[unit,station,"pause"] call server;
[!(station getVariable "fieldlink_broadcast_playing"),"pause failed"] call _check;
[unit,receiver,"tune",100] call server;
[receiver getVariable ["fieldlink_broadcast_tuned",0]==100,"receiver tune failed"] call _check;
[other,receiver,"tune",101] call server;
[receiver getVariable ["fieldlink_broadcast_tuned",0]==100,"unauthorized receiver retuned"] call _check;
[unit,receiver,"tune",109] call server;
[receiver getVariable ["fieldlink_broadcast_tuned",0]==100,"invalid receiver frequency accepted"] call _check;
[unit,receiver,"tune",0] call server;
[receiver getVariable ["fieldlink_broadcast_tuned",-1]==0,"local music selection failed"] call _check;
testDistance=50;private _before=count replies;[unit,station,"claim"] call server;
[count replies==_before+1 && {((replies select _before) select 1)=="Move within five metres of the station."},"distant operator did not receive explanation"] call _check;
testDistance=0;testInterface=true;testRemote=false;testPlayer=unit;
private _before=count replies;[unit,station,"claim"] call server;
[count replies==_before+1 && {(station getVariable "fieldlink_broadcast_operator")==unit},"hosted local claim failed"] call _check;
private _before=count replies;[other,station,"claim"] call server;
[count replies==_before,"local request impersonated hosted player"] call _check;
testRemote=true;testSender=8;private _before=count replies;[unit,station,"claim"] call server;
[count replies==_before,"host accepted spoofed remote sender"] call _check;
testSender=7;testInterface=false;testTime=testTime+1;
[unit,station,"refresh"] call server;
[((replies select (count replies-1)) select 1) find "Refreshing server library"==0,"refresh acknowledgement missing"] call _check;


aceCalls=[];scrollCalls=[];testAddAction={scrollCalls pushBack _this;};
// ACE functions are deliberately absent for the first binding attempt.
[station] call bind;[station] call bind;
[count scrollCalls==1 && {count aceCalls==0},"scroll fallback missing or duplicated"] call _check;
ace_interact_menu_fnc_createAction={_this};
ace_interact_menu_fnc_addActionToObject={aceCalls pushBack _this;};
[station] call bind;[station] call bind;
[count aceCalls==1 && {count scrollCalls==1},"late ACE binding or duplicate prevention failed"] call _check;
private _target=station;private _player=unit;
[call (((aceCalls select 0) select 3) select 4),"undamaged station ACE action hidden"] call _check;

testDisplay="Land_HelipadEmpty_F" createVehicle [0,0,0];
testDisplay setVariable ["object",station];uiRefreshes=0;testInterface=true;testHosted=false;testRemote=true;testSender=2;
[station,"Ready",["A"],[0],1] call response;
[uiRefreshes==1 && {(testDisplay getVariable "catalog") isEqualTo ["A"]},"server reply not applied on client"] call _check;
testSender=7;[station,"Forged",[],[],0] call response;
[uiRefreshes==1 && {testDisplay getVariable "notice"=="Ready"},"client accepted forged reply"] call _check;
testHosted=true;testRemote=false;[station,"Host ready",["B"],[1],1] call response;
[uiRefreshes==2 && {testDisplay getVariable "connected"} && {testDisplay getVariable "notice"=="Host ready"},"local host reply not applied"] call _check;
testRemote=true;testSender=7;[station,"Forged host",[],[],0] call response;
[uiRefreshes==2,"host accepted forged client reply"] call _check;
testRemote=false;
[other,"Stale",[],[],0] call response;
[uiRefreshes==2,"reply for another station applied"] call _check;
station setDamage 1;
[!(call (((aceCalls select 0) select 3) select 4)),"destroyed station ACE action visible"] call _check;
private _this=unit;
[!(call compile (((scrollCalls select 0) select 1) select 7)),"destroyed station scroll action visible"] call _check;
fieldlink_fnc_broadcast_register=realRegister;fieldlink_broadcast_stations=[];deferred=[];
CBA_fnc_execNextFrame={deferred pushBack _this;};
private _hub="Land_HelipadEmpty_F" createVehicle [0,0,0];_hub setVariable ["isHub",true];
[other] call created;[objNull] call created;
[count deferred==0,"non-hub creation queued work"] call _check;
[_hub] call created;[_hub] call created;
[count deferred==2 && {fieldlink_broadcast_stations isEqualTo []},"creation was not deferred"] call _check;
{(_x select 1) call (_x select 0);} forEach deferred;
[count fieldlink_broadcast_stations==1 && {_hub getVariable "fieldlink_broadcast_id"==1},"duplicate creation registered twice"] call _check;
private _gone="Land_HelipadEmpty_F" createVehicle [0,0,0];_gone setVariable ["isHub",true];deferred=[];
[_gone] call created;deleteVehicle _gone;
{(_x select 1) call (_x select 0);} forEach deferred;
[count fieldlink_broadcast_stations==1,"deleted-before-registration hub retained"] call _check;
logs=[];fieldlink_fnc_main_rptLog={logs pushBack (call (_this select 0));};
missionNamespace setVariable ["debugTiming",false];testClock=20;
["test",19.98] call timing;
[count logs==0 && {isNil {missionNamespace getVariable "fieldlink_main_timing_test"}},"timing recorded while disabled"] call _check;
missionNamespace setVariable ["debugTiming",true];["test",19.98] call timing;
[count logs==1 && {(logs select 0) find "SLOW">=0},"slow timing not reported"] call _check;
testClock=20.1;["test",20.08] call timing;
[count logs==1,"slow timing spammed"] call _check;
testClock=31;["test",30.999] call timing;
[count logs==2 && {(logs select 1) find "SUMMARY">=0} && {(logs select 1) find "count=3">=0},"timing summary lost samples"] call _check;
missionNamespace setVariable ["debugTiming",false];testClock=50;["test",49] call timing;
[count logs==2,"disabled timing continued logging"] call _check;
logs=[];testClock=100;call frameTiming;
[count logs==0 && {isNil {missionNamespace getVariable "fieldlink_main_previousFrame"}},"frame timing ran while disabled"] call _check;
missionNamespace setVariable ["debugTiming",true];call frameTiming;
[count logs==0,"initial frame reported false hitch"] call _check;
testClock=100.08;call frameTiming;
[count logs==1 && {(logs select 0) find "frame gap">=0},"frame gap not reported"] call _check;
testClock=100.16;call frameTiming;[count logs==1,"frame logging not throttled"] call _check;
testClock=101.2;call frameTiming;[count logs==2,"frame logging did not resume"] call _check;
private _scanStation="Land_HelipadEmpty_F" createVehicle [0,0,0];
_scanStation setVariable ["fieldlink_broadcast_profile",["Test station",100,5000,false,true]];
private _snapshot=[receiver,[_scanStation,objNull]] call scan;
[(_snapshot select 0) isEqualTo [100],"scan did not discover named station / handle deleted object"] call _check;
_scanStation setVariable ["fieldlink_broadcast_profile",["Changed station",101,5000,false,true]];
[(_snapshot select 0) isEqualTo [100],"snapshot changed without a scan"] call _check;
private _otherSnapshot=[receiver,[_scanStation]] call scan;
[(_otherSnapshot select 0) isEqualTo [101] && {(_snapshot select 0) isEqualTo [100]},"new scan altered another snapshot"] call _check;
_scanStation setVariable ["fieldlink_broadcast_profile",["",100,5000,false,true]];
[([receiver,[_scanStation]] call scan) isEqualTo [[],[]],"unnamed station discovered"] call _check;
_scanStation setVariable ["fieldlink_broadcast_profile",["Far station",100,100,false,true]];
_scanStation setPos [10000,10000,0];
[([receiver,[_scanStation]] call scan) isEqualTo [[],[]],"out-of-range station discovered"] call _check;
[([objNull,[_scanStation]] call scan) isEqualTo [[],[]],"missing receiver scanned"] call _check;
logs=[];senderPolls=0;receiverPolls=0;testHosted=true;testInterface=true;testClock=200;
receiverStats="[true,1,2,3,[],4,5]";
testSenderStats={senderPolls=senderPolls+1;"[1,0,1,2,0,0]"};
testReceiverStats={receiverPolls=receiverPolls+1;receiverStats};
missionNamespace setVariable ["debugAudio",false];call diagnostics;
[senderPolls==0 && {receiverPolls==0} && {count logs==0},"disabled audio diagnostics polled or logged"] call _check;
missionNamespace setVariable ["debugAudio",true];call diagnostics;
[senderPolls==1 && {receiverPolls==1} && {count logs==2},"host audio diagnostics missing"] call _check;
testClock=202;call diagnostics;
[senderPolls==1 && {receiverPolls==1},"audio diagnostics not throttled"] call _check;
testClock=205;receiverStats="[true,1,10,8,[],6,8]";call diagnostics;
[(logs select 3) find "starved=6 (+2)" >=0 && {(logs select 3) find "deviceUnderruns=8 (+3)" >=0},"buffer counter deltas incorrect"] call _check;
testClock=210;testHosted=false;receiverStats="[true,0,0,0,[],0,0]";call diagnostics;
[senderPolls==2 && {receiverPolls==3} && {(logs select 4) find "starved=0 (+0)" >=0},"client-only/reconnect diagnostics incorrect"] call _check;
testClock=215;testHosted=true;testInterface=false;call diagnostics;
[senderPolls==3 && {receiverPolls==3},"dedicated diagnostics polled client"] call _check;
missionNamespace setVariable ["debugAudio",false];testClock=220;call diagnostics;
[senderPolls==3 && {receiverPolls==3},"disabled diagnostics kept polling"] call _check;
diag_log format ["PASS: %1 broadcast profile/authority/queue/interaction checks",_n];
} catch {diag_log ("FAIL: "+_exception);};
'''
Path('work/test-broadcast.sqf').write_text(program)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-broadcast.sqf'],capture_output=True,text=True)
output=r.stdout+r.stderr;print(output)
assert 'PASS:' in output and '[ERR]' not in output and '[WRN]' not in output
