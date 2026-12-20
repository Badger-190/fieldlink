"""Run production channel/validation logic with engine inventory and networking mocked."""
from pathlib import Path
import re
import subprocess

s = '''testLog={};
fieldlink_fnc_radios_defaults={ if ((_this param [0,"sr"]) == "lr") then {[300,301,false,"0000",false,"0000",7,1,2,false]} else {[1110,1111,false,"0000",false,"0000",7,1,2,false]} };
fieldlink_fnc_radios_request={lastRequest=+_this;};
fieldlink_radios_clientStates=createHashMapFromArray [["test",["sr"] call fieldlink_fnc_radios_defaults]];
fieldlink_radios_shortSelected="test";
fieldlink_radios_presetClient=[1,[]];
'''
for name in ["formatChannel", "presetValidate", "presetState", "channels"]:
    code = Path(f"addons/radios/functions/fnc_{name}.sqf").read_text().split('\n', 1)[1]
    code = re.sub(r'FIELDLINK_FUNC\(radios,(\w+)\)', r'fieldlink_fnc_radios_\1', code)
    code = re.sub(r'FIELDLINK_VAR\(radios,(\w+)\)', r'fieldlink_radios_\1', code)
    code = re.sub(r'FIELDLINK_QVAR\(radios,(\w+)\)', r'"fieldlink_radios_\1"', code)
    for key, value in {"FIELDLINK_RADIO_BASES": '["sr","lr"]', "FIELDLINK_SR_MIN_CHANNEL": "1000", "FIELDLINK_RADIO_MIN_CHANNEL": "300", "FIELDLINK_RADIO_MAX_CHANNEL": "5120", "FIELDLINK_LR_MAX_CHANNEL": "999"}.items():
        code = code.replace(key, value)
    code = code.replace('call FIELDLINK_FUNC(main,storageFlush);', '').replace('(call FIELDLINK_FUNC(main,storageNamespace))', 'profileNamespace')
    code = re.sub(r'FIELDLINK_FUNC\(main,rptLog\)', 'testLog', code)
    s += f'fieldlink_fnc_radios_{name}={{'+code+'};\n'
s += r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _r=[["Squad 2","120.0","SR",0,"0000",false,"121.1","1234",true]] call fieldlink_fnc_radios_presetValidate;
[count _r==9,"paired channel validation"] call _check;
[(_r select 6)==1211 && {(_r select 7)=="1234"},"additional code/frequency"] call _check;
[([["Bad","120","SR",0,"0000",false,"40","0000",false]] call fieldlink_fnc_radios_presetValidate) isEqualTo [],"cross-band pair accepted"] call _check;
[([["Legacy","120","SR",0,"0000",false]] call fieldlink_fnc_radios_presetValidate) isEqualTo ["Legacy",1200,"SR",0,"0000",false],"legacy preset changed"] call _check;
[count (["rows","SR"] call fieldlink_fnc_radios_channels)==10,"ten base channels"] call _check;
private _plan=profileNamespace getVariable "fieldlink_channelPlan_SR";
_plan set [1,["Squad 2",1200,"0000",false,1211,"1234",true]];
profileNamespace setVariable ["fieldlink_channelPlan_SR",_plan];
["swap","SR",1] call fieldlink_fnc_radios_channels;
[lastRequest isEqualTo ["channel","test",[1200,1211,false,"0000",true,"1234",7,1,2,false]],"swap must preserve master volume/ears and replace both frequencies/codes"] call _check;
["capture","SR"] call fieldlink_fnc_radios_channels;
[(profileNamespace getVariable "fieldlink_channelPlan_SR") select 1 isEqualTo (_plan select 1),"unacknowledged swap captured old frequencies"] call _check;
["monitor","SR",1] call fieldlink_fnc_radios_channels;
[fieldlink_radios_scanning,"monitor automatically enables scanning"] call _check;
[count (profileNamespace getVariable "fieldlink_channelMonitors_SR")==1,"monitor did not select"] call _check;
[lastRequest select 0=="channel","monitor retuned radio"] call _check;
["monitor","SR",1] call fieldlink_fnc_radios_channels;
[(profileNamespace getVariable "fieldlink_channelMonitors_SR") isEqualTo [],"monitor toggle failed"] call _check;
[!fieldlink_radios_scanning,"last monitor removed should disable scanning"] call _check;
["gain","SR",[0,-.3]] call fieldlink_fnc_radios_channels;
[abs ((profileNamespace getVariable "fieldlink_channelGain_SR_0")-.7)<.001 && {isNil {profileNamespace getVariable "fieldlink_channelGain_SR_1"}},"independent PRI volume"] call _check;
fieldlink_radios_prioritySlot=-1;
["priority","LR",1] call fieldlink_fnc_radios_channels;[fieldlink_radios_prioritySlot==3,"priority slot"] call _check;
["priority","LR",1] call fieldlink_fnc_radios_channels;[fieldlink_radios_prioritySlot== -1,"priority disable"] call _check;
fieldlink_radios_presetClient=[2,[["mission1","Mission squad",1220,"SR","0000",false,1230,"0000",false]]];
private _rows=["rows","SR"] call fieldlink_fnc_radios_channels;
[(_rows select 0 select 0)=="local0" && {fieldlink_channelSelected_SR==1},"mission channels leaked into personal programmer"] call _check;
[count _rows==10,"personal slots changed by mission"] call _check;

[(["status","SR"] call fieldlink_fnc_radios_channels) find "SWITCHING"==0,"unacknowledged selection shown as active"] call _check;
fieldlink_radios_clientStates set ["test",lastRequest select 2];
fieldlink_channelPending_SR=0;
[(["status","SR"] call fieldlink_fnc_radios_channels)=="CH 2: Squad 2","confirmed channel not displayed"] call _check;
["monitor","SR",1] call fieldlink_fnc_radios_channels;
private _saved=["export","SR"] call fieldlink_fnc_radios_channels;
private _new=["Squad 3","122","SR",0,"0000",false,"123","0000",false];
[["put","SR",[1,_new]] call fieldlink_fnc_radios_channels,"edit rejected valid channel"] call _check;
private _rows=["rows","SR"] call fieldlink_fnc_radios_channels;
[(str ["Squad 3",1220,"0000",false]) in (profileNamespace getVariable "fieldlink_channelMonitors_SR"),"monitor did not follow edited channel"] call _check;
[(_saved select 0 select 1 select 0)=="Squad 2","saved snapshot mutated by editing"] call _check;
[["put","SR",[-1,_new]] call fieldlink_fnc_radios_channels,"add channel failed"] call _check;
[count (["rows","SR"] call fieldlink_fnc_radios_channels)==11,"extra channel missing"] call _check;
[!(["put","SR",[-1,["Bad","30","SR",0,"0000",false,"31","0000",false]]] call fieldlink_fnc_radios_channels),"out of band channel accepted"] call _check;
[["restore","SR",_saved] call fieldlink_fnc_radios_channels,"restore failed"] call _check;
[count (["rows","SR"] call fieldlink_fnc_radios_channels)==10,"restore did not replace personal plan"] call _check;
[(profileNamespace getVariable "fieldlink_channelMonitors_SR") isEqualTo (_saved select 1),"restore lost monitors"] call _check;
[!(["restore","SR",[[["Bad"]],[],"local0"]] call fieldlink_fnc_radios_channels),"malformed save accepted"] call _check;
private _manual=+(fieldlink_radios_clientStates get "test");_manual set [0,1250];fieldlink_radios_clientStates set ["test",_manual];
["capture","SR"] call fieldlink_fnc_radios_channels;
[(["status","SR"] call fieldlink_fnc_radios_channels)=="MANUAL","manual retune mislabeled"] call _check;
[((profileNamespace getVariable "fieldlink_channelPlan_SR") select 1 select 1)==1200,"manual tuning overwrote saved channel"] call _check;

["monitor","LR",0] call fieldlink_fnc_radios_channels;
[(["scanRows","LR"] call fieldlink_fnc_radios_channels) isEqualTo [[300,-1,1]],"LR scan should only contain monitored primary"] call _check;
[(["scanRows","SR"] call fieldlink_fnc_radios_channels) isEqualTo [[1200,-1,0]],"SR scan included ADD or wrong protection"] call _check;
["monitor","SR",1] call fieldlink_fnc_radios_channels;
[fieldlink_radios_scanning,"removing SR monitor stopped LR scanning"] call _check;
["monitor","LR",0] call fieldlink_fnc_radios_channels;
[!fieldlink_radios_scanning,"last monitor across families did not stop scanning"] call _check;
["swap","SR",1] call fieldlink_fnc_radios_channels;
fieldlink_channelPending_SR=-1;
["capture","SR"] call fieldlink_fnc_radios_channels;
[(["status","SR"] call fieldlink_fnc_radios_channels)=="MANUAL","timed out swap remained pending forever"] call _check;
diag_log format ["PASS: %1 production channel checks",_n];
'''
Path('work/test-radio-channels.sqf').write_text(s)
r = subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe', '-a', '--suppress-welcome', '--no-work-print', '-i', 'work/test-radio-channels.sqf'], capture_output=True, text=True)
out = r.stdout + r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
