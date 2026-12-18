"""Production plan policy/geometry plus planner UI payload tests. No Arma runtime claims."""
from pathlib import Path
import re, subprocess

s = ''
for name in ['catalog','drawingValidate','markerValidate','opsArea','opsValidate','markerEdit','markerMenuStep','plannerValidate','plannerPublish']:
    code=Path(f'addons/tablet/functions/fnc_{name}.sqf').read_text().split('\n',1)[1]
    code=re.sub(r'FIELDLINK_FUNC\((\w+),(\w+)\)',r'fieldlink_fnc_\1_\2',code)
    code=code.replace('worldName','"Altis"').replace('worldSize','30000')
    if name=='markerValidate':code=code.replace('isClass (configFile >> "CfgMarkers" >> _class)', '(_class in ["b_inf","mil_dot"])')
    # Preserve the parameter name, only substitute engine default expressions.
    code=code.replace('_30000','_worldSize')
    s+=f'fieldlink_fnc_tablet_{name}={{'+code+'};\n'
s+=r'''
private _n=0;private _check={params ["_ok","_why"];if (!_ok) then {throw _why;};_n=_n+1;};
private _area=[[100,100],[500,100],[500,500],[100,500]];
private _phases=[["Alpha","First",_area],["Bravo","Second",_area]];
private _file=[1,"Altis",["Operation",[],[],_phases],["a","b"]];
[[_file] call fieldlink_fnc_tablet_plannerValidate,"valid portable plan rejected"] call _check;
[!([_file,"Tanoa"] call fieldlink_fnc_tablet_plannerValidate),"wrong terrain accepted"] call _check;
private _bad=+_file;_bad set [0,2];[!([_bad] call fieldlink_fnc_tablet_plannerValidate),"unknown version accepted"] call _check;
_bad=+_file;_bad set [3,["a","a"]];[!([_bad] call fieldlink_fnc_tablet_plannerValidate),"duplicate phase IDs accepted"] call _check;
_bad=+_file;_bad set [3,["a"]];[!([_bad] call fieldlink_fnc_tablet_plannerValidate),"phase ID mismatch accepted"] call _check;
_bad=[1,"Altis",["Broken",[],[],[["cross","",[[100,100],[500,500],[100,500],[500,100]]]]],["a"]];
[!([_bad] call fieldlink_fnc_tablet_plannerValidate),"crossing outline accepted"] call _check;
private _new=[[],_file,0,-1,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[_new select 0 && {(_new select 2 select 2)==0},"new operation not at first phase"] call _check;
private _record=["id","WEST","owner","name",4,_file select 2,[],1,"Altis",["a","b"]];
private _reordered=[1,"Altis",["Edited",[],[],[_phases select 1,_phases select 0]],["b","a"]];
private _r=[_record,_reordered,4,-1,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[_r select 0 && {(_r select 2 select 2)==0},"active phase not preserved after reorder"] call _check;
_r=[_record,_reordered,3,-1,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[!(_r select 0) && {(_r select 1 find "CONFLICT")==0},"stale revision accepted"] call _check;
private _removed=[1,"Altis",["Removed",[],[],[_phases select 0]],["a"]];
_r=[_record,_removed,4,-1,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[!(_r select 0),"deleted active phase silently replaced"] call _check;
_r=[_record,_removed,4,0,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[_r select 0 && {(_r select 2 select 2)==0},"explicit replacement rejected"] call _check;
_r=[_record,_removed,4,2,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[!(_r select 0),"invalid replacement index accepted"] call _check;
_r=[[],[1,"Altis",["",[],[],[]],[]],0,-1,"Altis",30000] call fieldlink_fnc_tablet_plannerPublish;
[!(_r select 0),"empty operation published"] call _check;
[(_record select 4)==4 && {(_record select 7)==1},"policy mutated live record"] call _check;
private _imported=[[100,100,0],21,"Friendly",-1,0,-1,0,-1,1,90,"b_inf",[.2,.4,1,1]];
private _mark=[_imported,30000] call fieldlink_fnc_tablet_markerValidate;
[count _mark==12 && {(_mark select 10)=="b_inf"},"imported symbol lost"] call _check;
private _turned=[_mark,"rotate",0,[100,100],[200,100],true] call fieldlink_fnc_tablet_markerEdit;
[(_turned select 9)==90 && {(_turned select 10)=="b_inf"},"rotation lost imported icon"] call _check;
private _retag=[_mark,"type",0,""] call fieldlink_fnc_tablet_markerMenuStep;
[count (_retag select 2)==10,"changing type retained original imported symbol"] call _check;
_mark=+_imported;_mark set [10,"../../texture.paa"];
[([_mark,30000] call fieldlink_fnc_tablet_markerValidate) isEqualTo [],"arbitrary import texture accepted"] call _check;
_mark=+_imported;_mark set [11,[1,1,2,1]];
[([_mark,30000] call fieldlink_fnc_tablet_markerValidate) isEqualTo [],"invalid imported color accepted"] call _check;
diag_log format ["PASS: %1 Op Board policy, geometry and imported marker checks",_n];
'''
Path('work/test-opboard-planner.sqf').write_text(s)
r=subprocess.run(['work/sqfvm/sqfvm_windows_x64/sqfvm.exe','-a','--suppress-welcome','--no-work-print','-i','work/test-opboard-planner.sqf'],capture_output=True,text=True)
out=r.stdout+r.stderr;print(out);assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out

from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    browser=p.chromium.launch()
    page=browser.new_page(viewport={'width':470,'height':1000})
    page.add_init_script('window.sent=[];window.__testSend=(a,v)=>sent.push([a,v]);')
    page.goto(Path('addons/tablet/ui/planner.html').resolve().as_uri())
    phases=[['Phase One','Secure the crossing',[[100,100],[500,100],[500,500],[100,500]]]]
    state=[['Example Op',[],[],phases],[['Example','Example Op','Altis',1,'2026-12-16 10:00 UTC',True]],[], 'Private draft. Ready to edit.',False,True,'','WEST','',False,0,False,False,-1,False,False,[],False,-1,-1]
    page.evaluate('s=>Planner.state(s)',state)
    page.locator('#title').fill('Quoted "title" <script>bad</script>')
    page.locator('#title').dispatch_event('change')
    event=page.evaluate('sent.at(-1)');assert event[0]=='meta' and event[1][0]==[ord(c) for c in 'Quoted "title" <script>bad</script>']
    assert page.locator('script').count()==1
    page.locator('#filename').fill('Fresh Draft');page.locator('#saveAs').click()
    assert page.evaluate('sent.at(-1)')==['save',[[ord(c) for c in 'Fresh Draft'],False]]
    page.locator('#filename').fill('Example');page.locator('#saveAs').click()
    assert page.locator('#confirmAction').is_visible()
    page.locator('#confirmAction').get_by_text('Cancel',exact=True).click()
    page.locator('summary').filter(has_text='Saved files').click()
    page.locator('#loadFile').click()
    assert page.evaluate('sent.at(-1)')==['loadFile',[[ord(c) for c in 'Example'],'WEST','',True]]
    state[1][0][5]=False;page.evaluate('s=>Planner.state(s)',state)
    assert page.locator('#loadFile').is_disabled() and page.locator('#editFile').is_disabled()
    state[1][0][5]=True;state[4]=True;page.evaluate('s=>Planner.state(s)',state)
    page.locator('#new').click();assert page.locator('#confirmAction').is_visible()
    page.locator('#confirmAction').get_by_text('Cancel',exact=True).click()
    state[17]=True;page.evaluate('s=>Planner.state(s)',state);assert page.locator('#prompt').is_visible()
    state[17]=False;state[4]=False;page.evaluate('s=>Planner.state(s)',state)
    assert page.evaluate('document.documentElement.scrollWidth<=innerWidth')
    page.screenshot(path='work/opboard-planner-panel.png',full_page=True)
    browser.close()
print('PASS: planner UI text encoding, safe rendering, file actions, overwrite/unsaved prompts, terrain block and width')
