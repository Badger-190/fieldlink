"""Registry and untouched-device fast path using production SQF and engine type shims."""
from pathlib import Path
import re, subprocess
root=Path('addons/speaker/functions')
def src(name):
 return (root/f'fnc_{name}.sqf').read_text().split('\n',1)[1]
register=src('register')
for cls in ['fieldlink_speaker_charge6','LandVehicle','Air','Ship']:
 register=register.replace(f'_object isKindOf "{cls}"',f'(_object getVariable ["kind",""]) == "{cls}"')
tick=src('tick'); init=src('postInit')
assert 'allMissionObjects' not in tick and ' = vehicles ' not in tick
assert init.index('"EntityCreated"') < init.index('allMissionObjects')
assert 'pushBackUnique' in register
assert tick.index('speaker,seats') < tick.index('speaker,needsUpdate')
assert tick.index('speaker,needsUpdate') < tick.index('call fieldlink_fnc_broadcast_receiver')
program='register={'+register+'};needsUpdate={'+src('needsUpdate')+'};\n'
program+=r'''
try {
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
fieldlink_speaker_registry=[];
[objNull] call register;
[count fieldlink_speaker_registry==0,"null registered"] call _check;
private _unrelated="Land_HelipadEmpty_F" createVehicle [0,0,0];
[_unrelated] call register;
[count fieldlink_speaker_registry==0,"unrelated object registered"] call _check;
{
 private _o="Land_HelipadEmpty_F" createVehicle [0,0,0];_o setVariable ["kind",_x];
 [_o] call register;[_o] call register;
 [count fieldlink_speaker_registry==_forEachIndex+1,"missing or duplicate supported object"] call _check;
} forEach ["fieldlink_speaker_charge6","LandVehicle","Air","Ship"];
private _radio=fieldlink_speaker_registry select 1;
[!([_radio] call needsUpdate),"untouched radio processed"] call _check;
_radio setVariable ["fieldlink_speaker_playing",true];
[[_radio] call needsUpdate,"playing radio skipped"] call _check;
_radio setVariable ["fieldlink_speaker_playing",false];_radio setVariable ["fieldlink_broadcast_tuned",100];
[[_radio] call needsUpdate,"broadcast tuned receiver skipped"] call _check;
_radio setVariable ["fieldlink_broadcast_tuned",0];_radio setVariable ["fieldlink_speaker_stream",true];
[[_radio] call needsUpdate,"stream revocation skipped"] call _check;
_radio setVariable ["fieldlink_speaker_stream",false];_radio setVariable ["fieldlink_speaker_source",_unrelated];
[[_radio] call needsUpdate,"paused source skipped"] call _check;
_radio setVariable ["fieldlink_speaker_source",objNull];
[[_radio] call needsUpdate,"previously used radio cleanup skipped"] call _check;
_radio setDamage 1;[_radio] call register;
[count fieldlink_speaker_registry==4,"dead vehicle lost or duplicated"] call _check;
_radio setDamage 0;
[_radio in fieldlink_speaker_registry,"revived vehicle lost"] call _check;
deleteVehicle _radio;
fieldlink_speaker_registry=fieldlink_speaker_registry select {!isNull _x};
[count fieldlink_speaker_registry==3,"deleted object retained"] call _check;
diag_log format ["PASS: %1 speaker registry/inactive-device checks",_n];
} catch {diag_log ("FAIL: "+_exception);};
'''
Path('work/test-speaker-work.sqf').write_text(program)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-speaker-work.sqf'],capture_output=True,text=True)
output=r.stdout+r.stderr;print(output)
assert 'PASS:' in output and '[ERR]' not in output and '[WRN]' not in output
