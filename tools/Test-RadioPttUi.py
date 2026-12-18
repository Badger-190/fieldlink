"""Exercise production PTT dispatch with engine displays, focus and CBA bindings mocked."""
from pathlib import Path
import re
import subprocess

def source(name):
    code = Path(f'addons/radios/functions/fnc_{name}.sqf').read_text().split('\n', 1)[1]
    code = re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)', r'"fieldlink_\1_\2"', code)
    code = re.sub(r'FIELDLINK_VAR\((\w+),(\w+)\)', r'fieldlink_\1_\2', code)
    code = re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)', r'fieldlink_fnc_\1_\2', code)
    for key, value in {'FIELDLINK_NAME':'"Fieldlink"','FIELDLINK_KEY_LSHIFT':'42','FIELDLINK_KEY_RSHIFT':'54','FIELDLINK_KEY_LCTRL':'29','FIELDLINK_KEY_RCTRL':'157','FIELDLINK_KEY_LALT':'56','FIELDLINK_KEY_RALT':'184'}.items():
        code = code.replace(key, value)
    return code.replace('disableSerialization;', '').replace('displayNull', 'objNull')

blocked = source('pttBlocked').replace('call fieldlink_fnc_radios_arsenalActive', '('+source('arsenalActive')+')').replace('isGameFocused', 'testFocused')
blocked = blocked.replace('!isNull (uiNamespace getVariable ["RscDisplayArsenal",objNull])', 'testVanilla')
blocked = blocked.replace('!isNull (findDisplay FIELDLINK_ACE_ARSENAL_IDD)', 'testAceId')
blocked = blocked.replace('!isNull (uiNamespace getVariable ["fieldlink_radios_aceArsenalDisplay",objNull])', 'testAceEvent')
ptt = source('ptt').replace('isNull player', 'testNoPlayer').replace('[player,', '[objNull,')
dispatch = source('pttUi').split('\n{\n    if !(_x getVariable')[0] + '\nfalse'
s = 'fieldlink_fnc_radios_pttBlocked={'+blocked+'};\n'
s += 'fieldlink_fnc_radios_ptt={'+ptt+'};\n'
s += 'fieldlink_fnc_radios_pttKeyMatch={'+source('pttKeyMatch')+'};\n'
s += 'fieldlink_fnc_radios_pttUi={'+dispatch+'};\n'
s += r'''
testFocused=true;testVanilla=false;testAceId=false;testAceEvent=false;testNoPlayer=false;testCanTalk=true;fieldlink_voice_level=1;
fieldlink_fnc_voice_communication={ [true,true,testCanTalk,true,1,false] };
private _bindings=createHashMapFromArray [["primaryPTT",[[58,[false,false,false]]]],["additionalPTT",[[58,[false,true,false]]]],["longPrimaryPTT",[[58,[false,false,true]]]],["longAdditionalPTT",[[58,[false,true,true]]]]];
CBA_fnc_getKeybind={params ["","_action"];[0,0,0,0,0,0,0,0,_bindings get _action]};
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _names=["fieldlink_radios_primaryPTT","fieldlink_radios_additionalPTT","fieldlink_radios_longPrimaryPTT","fieldlink_radios_longAdditionalPTT"];
["reset"] call fieldlink_fnc_radios_pttUi;
{
 private _slot=_forEachIndex;
 ["down",["tablet",58,false,_x select 0,_x select 1]] call fieldlink_fnc_radios_pttUi;
 [missionNamespace getVariable (_names select _slot),"PTT blocked in ordinary UI"] call _check;
 // Key up on a different screen, after all modifiers were released.
 ["up",["repair",58,false,false,false]] call fieldlink_fnc_radios_pttUi;
 [! (missionNamespace getVariable (_names select _slot)),"release across displays/modifiers failed"] call _check;
} forEach [[false,false],[true,false],[false,true],[true,true]];
_bindings set ["primaryPTT",[[30,[false,false,false]],[241,[false,false,false]]]];
["down",["medical",30,false,false,false]] call fieldlink_fnc_radios_pttUi;
[fieldlink_radios_primaryPTT,"rebound key failed"] call _check;
_bindings set ["primaryPTT",[[31,[false,false,false]],[241,[false,false,false]]]];
["up",["medical",30]] call fieldlink_fnc_radios_pttUi;
[!fieldlink_radios_primaryPTT,"held key could not release after rebind"] call _check;
["down",["medical",241,false,false,false]] call fieldlink_fnc_radios_pttUi;
[fieldlink_radios_primaryPTT,"alternate mouse binding failed"] call _check;
["unload",["unrelated"]] call fieldlink_fnc_radios_pttUi;[fieldlink_radios_primaryPTT,"unrelated display unload cleared PTT"] call _check;
["unload",["medical"]] call fieldlink_fnc_radios_pttUi;[!fieldlink_radios_primaryPTT,"closed display left PTT held"] call _check;
{
 missionNamespace setVariable [_x,true];
 [!( [0,true,["screen",31]] call fieldlink_fnc_radios_ptt),"arsenal/death gate failed"] call _check;
 missionNamespace setVariable [_x,false];
} forEach ["testVanilla","testAceId","testAceEvent","testNoPlayer"];
testFocused=false;[!( [0,true,["screen",31]] call fieldlink_fnc_radios_ptt),"unfocused game transmitted"] call _check;testFocused=true;
testCanTalk=false;[!( [0,true,["screen",31]] call fieldlink_fnc_radios_ptt),"communication policy bypassed"] call _check;testCanTalk=true;
["down",["screen",31,false,false,false]] call fieldlink_fnc_radios_pttUi;["reset"] call fieldlink_fnc_radios_pttUi;
[!fieldlink_radios_primaryPTT,"arsenal entry reset failed"] call _check;
[[29,[false,false,false],[[29,[false,true,false]]]] call fieldlink_fnc_radios_pttKeyMatch,"modifier-only binding failed"] call _check;
[!([58,[false,true,false],[[58,[false,false,false]]]] call fieldlink_fnc_radios_pttKeyMatch),"PRI matched ADD modifiers"] call _check;
diag_log format ["PASS: %1 production PTT UI checks",_n];
'''
heartbeat=source('uiTick').split('private _display =')[0].replace('!hasInterface || {isNull player}','false')
s+='\nfieldlink_fnc_radios_presetWatch={testPresetWatch=true;};testPresetWatch=false;\ntestHeartbeat={'+heartbeat+'};\n'+r"""
[[],123] call testHeartbeat;
[testPresetWatch,"PFH PTT dispatch prevented Zeus preset watcher"] call _check;
diag_log format ["PASS: %1 PTT checks including real PFH arguments",_n];
"""
Path('work/test-radio-ptt-ui.sqf').write_text(s)
r = subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-radio-ptt-ui.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr
print(out)
assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out
