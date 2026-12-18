"""Exercise production server state transitions with remote/engine transport shims."""
from pathlib import Path
import re,subprocess
s=''
for name in ['catalog','drawingValidate','markerValidate','opsArea','opsValidate','plannerValidate','plannerPublish','plannerServer']:
    code=Path(f'addons/tablet/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    code=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',code)
    code=code.replace('worldName','"Altis"').replace('worldSize','30000').replace('_30000','_worldSize')
    if name=='plannerServer':
        for a,b in [('isServer','testServer'),('isRemoteExecuted','testRemote'),('remoteExecutedOwner','testSender'),('isPlayer _unit','testPlayer'),('owner _unit','testOwner'),('getPlayerUID _unit','"user"'),('!isNull getAssignedCuratorLogic _unit','testZeus'),('side group _unit','west'),('alive _unit','testAlive'),('items _unit','testItems'),('name _unit','"Commander"'),('diag_tickTime','testTime')]:code=code.replace(a,b)
        code=code.replace('[_kind,_data] remoteExecCall ["fieldlink_fnc_tablet_plannerResponse",testOwner];','replies pushBack [_kind,_data];')
        code=code.replace('{if (count _y < 10', '{private _y=fieldlink_tablet_operations get _x;if (count _y < 10').replace('private _rows = [];{if', 'private _rows = [];{private _y=fieldlink_tablet_operations get _x;if').replace('forEach fieldlink_tablet_operations;', 'forEach (keys fieldlink_tablet_operations);')
        code=code.replace('parseSimpleArray ((_upload select 2) joinString "")','testWire get ((_upload select 2) joinString "")')
    s+=f'fieldlink_fnc_tablet_{name}={{'+code+'};\n'
s+=r'''
fieldlink_fnc_main_rptLog={};
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
testServer=true;testRemote=true;testSender=5;testOwner=5;testPlayer=true;testZeus=false;testAlive=true;testItems=["fieldlink_tablet"];testTime=100;
private _unit="B_Soldier_F" createVehicle [100,100,0];
fieldlink_tablet_operations=createHashMap;fieldlink_tablet_sessions=createHashMapFromArray [["user",[_unit,west,"Battlefield Commander"]]];
private _file=[1,"Altis",["Operation",[],[],[["Alpha","",[[100,100],[500,100],[500,500],[100,500]]]]],["a"]];
testWire=createHashMapFromArray [["first",["",0,"WEST",_file,-1]]];replies=[];
testSender=99;[_unit,"upload",["t1",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==0 && {replies isEqualTo []},"spoofed owner published"] call _check;
testSender=5;fieldlink_tablet_sessions set ["user",[_unit,west,"Infantryman"]];
[_unit,"upload",["t1",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==0 && {(replies select 0 select 0)=="error"},"ordinary player published"] call _check;
fieldlink_tablet_sessions set ["user",[_unit,west,"Battlefield Commander"]];testItems=[];
[_unit,"upload",["t1",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==0,"BFC without tablet published"] call _check;
testItems=["fieldlink_tablet"];replies=[];
[_unit,"upload",["t1",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==1 && {(replies select 0 select 0)=="published"},"authorized publish failed"] call _check;
private _id=replies select 0 select 1 select 0;private _r=fieldlink_tablet_operations get _id;
[(_r select 4)==1 && {(_r select 9) isEqualTo ["a"]},"publication metadata missing"] call _check;
[_unit,"upload",["t1",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==1 && {(_r select 4)==1},"duplicate publication changed state"] call _check;
testWire set ["stale",[_id,0,"WEST",_file,-1]];replies=[];
[_unit,"upload",["t2",0,1,"stale"]] call fieldlink_fnc_tablet_plannerServer;
[(replies select 0 select 0)=="error" && {(_r select 4)==1},"stale revision overwrote live operation"] call _check;
testWire set ["edit",[_id,1,"WEST",_file,-1]];replies=[];
[_unit,"upload",["t3",0,2,"ed"]] call fieldlink_fnc_tablet_plannerServer;
[(_r select 4)==1 && {replies isEqualTo []},"incomplete transfer published"] call _check;
[_unit,"upload",["t3",1,2,"it"]] call fieldlink_fnc_tablet_plannerServer;
[(_r select 4)==2 && {(replies select 0 select 0)=="published"},"ordered chunks did not publish"] call _check;
private _foreign=+_file;_foreign set [1,"Tanoa"];testWire set ["wrong",["",0,"WEST",_foreign,-1]];
[_unit,"upload",["t4",0,1,"wrong"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==1,"wrong terrain published"] call _check;
testZeus=true;fieldlink_tablet_sessions=createHashMap;testItems=[];testWire set ["east",["",0,"EAST",_file,-1]];
[_unit,"upload",["t5",0,1,"east"]] call fieldlink_fnc_tablet_plannerServer;
[count fieldlink_tablet_operations==2,"Zeus without tablet could not publish selected side"] call _check;
testZeus=false;testItems=["fieldlink_tablet"];fieldlink_tablet_sessions set ["user",[_unit,west,"Battlefield Commander"]];replies=[];
[_unit,"list",[]] call fieldlink_fnc_tablet_plannerServer;
[count (replies select 0 select 1)==1,"opposing side operation disclosed"] call _check;
testRemote=false;replies=[];[_unit,"upload",["t6",0,1,"first"]] call fieldlink_fnc_tablet_plannerServer;
[replies isEqualTo [] && {count fieldlink_tablet_operations==2},"nonremote call bypassed entry guard"] call _check;
diag_log format ["PASS: %1 production server authorization, revision, chunking, idempotency and side-isolation checks",_n];
'''
Path('work/test-opboard-server.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-opboard-server.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr;print(out);assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
