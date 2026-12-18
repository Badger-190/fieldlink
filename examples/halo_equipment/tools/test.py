"""Offline checks against production Fieldlink family code and the generated browser."""
from pathlib import Path
import json, re, subprocess, tempfile
from playwright.sync_api import sync_playwright

ROOT=Path(__file__).resolve().parents[1]
REPO=ROOT.parents[1]
ADDON=ROOT/'addons/main'
config=(ADDON/'config.cpp').read_text().replace('#include "script_component.hpp"','').replace('#include "instances.hpp"',(ADDON/'instances.hpp').read_text())
config=config.replace('{MAJOR,MINOR,PATCH,BUILD}','{0,1,0,1}')
for kind,band in [('152','fieldlink_radio_152'),('lr','fieldlink_radio_lr')]:
 config=config.replace(f'class fieldlink_radio_{kind};',f'class fieldlink_radio_{kind} {{fieldlink_radios_item=1;fieldlink_radios_base="{band}";}};')
for cls,kind in [('fieldlink_tablet','Tablet'),('fieldlink_signal_detector','SignalTool'),('fieldlink_radio_programmer','Programmer')]:
 config=config.replace(f'class {cls};',f'class {cls} {{fieldlink_deviceType="{kind}";}};')
source=(REPO/'addons/radios/functions/fnc_family.sqf').read_text().split('\n',1)[1]
source=re.sub(r'FIELDLINK_QVAR\((\w+),(\w+)\)',r'"fieldlink_\1_\2"',source)
for a,b in {'FIELDLINK_VEHICLE_RADIO_PREFIX':'"vehicle:"','FIELDLINK_RADIO_BASES':'["fieldlink_radio_152","fieldlink_radio_lr"]','FIELDLINK_LR_BASE':'"fieldlink_radio_lr"','FIELDLINK_RADIO_POOL':'256'}.items():source=source.replace(a,b)
script='family={'+source+'};\n'+r'''
private _n=0;private _check={params ["_ok","_label"];if (!_ok) then {throw _label;};_n=_n+1;};
{
 private _style=_x;
 {
  private _cls="ib_halo_"+_style+"_"+_x;
  [[_cls] call family == _cls,"prototype "+_cls] call _check;
  for "_i" from 1 to 256 do {
   private _id=_cls+"_"+str _i;
   [[_id] call family == _cls,"identity "+_id] call _check;
   [getNumber(configFile >> "CfgWeapons" >> _id >> "scope")==1,"hidden "+_id] call _check;
   [getText(configFile >> "CfgWeapons" >> _id >> "fieldlink_uiProvider")=="ib_halo_"+_style,"provider "+_id] call _check;
  };
 } forEach ["sr","lr"];
} forEach ["odst","spartan","marine"];
{
 _x params ["_cls","_kind"];
 [getText(configFile >> "CfgWeapons" >> _cls >> "fieldlink_deviceType")==_kind,"device capability "+_cls] call _check;
} forEach [["ib_halo_tablet","Tablet"],["ib_halo_programmer","Programmer"],["ib_halo_signal","SignalTool"]];
diag_log format ["PASS: %1 production family, identity and item capability checks",_n];
'''
with tempfile.TemporaryDirectory(prefix='fieldlink-halo-tests-') as temp:
 f=Path(temp)/'test.sqf';f.write_text(script)
 cfg=Path(temp)/'config.cpp';cfg.write_text(config)
 vm=REPO/'work/sqfvm/sqfvm_windows_x64/sqfvm.exe'
 r=subprocess.run([str(vm),'-a','--suppress-welcome','--no-work-print','--input-config',str(cfg),'-i',str(f)],capture_output=True,text=True)
 out=r.stdout+r.stderr
 print('\n'.join(x for x in out.splitlines() if 'PASS:' in x or '[ERR]' in x))
 assert 'PASS:' in out and '[ERR]' not in out and '[WRN]' not in out,out[-4000:]
layout=json.loads((ROOT/'previews/layouts.json').read_text())
for name,d in layout.items():
 assert len(d['buttons'])==21
 for key,r in d['buttons'].items():
  assert min(r)>=0 and r[0]+r[2]<=1 and r[1]+r[3]<=1,(name,key)
 boxes=list(d['buttons'].items())+[(k,d[k]) for k in ['screen','entry','ear','speaker']]
 for i,(a,x) in enumerate(boxes):
  for b,y in boxes[i+1:]:
   overlap=min(x[0]+x[2],y[0]+y[2])-max(x[0],y[0])>1e-6 and min(x[1]+x[3],y[1]+y[3])-max(x[1],y[1])>1e-6
   assert not overlap,(name,a,b)
print('PASS: all radio controls present, in bounds and non-overlapping')
html=(ADDON/'ui/tablet.html').read_text();skin=(ADDON/'tablet.css').read_text()
assert html.replace('<style>'+skin+'</style></head>','</head>',1)==(REPO/'addons/tablet/ui/tablet.html').read_text()
with sync_playwright() as p:
 browser=p.chromium.launch()
 for width,height in [(1280,800),(960,540),(1920,1080)]:
  page=browser.new_page(viewport={'width':width,'height':height},reduced_motion='reduce')
  errors=[];page.on('pageerror',lambda e:errors.append(str(e)))
  page.goto((ADDON/'ui/tablet.html').as_uri())
  state=['home','Battlefield Commander',[],[['bft']*6,True,True,True,True,True,6],[],[],6,'Infantry',['home','bft','settings','messages','mysquad','intel','opboard','orbat','support','cameras','uav'],[],'Battlefield Commander',False,True,False,['',[]],[['','Built-in appearance']]]
  page.evaluate('s=>Fieldlink.render(s)',state)
  assert page.locator('.home .app').count()>0
  assert page.locator('.home .apps').evaluate('(e)=>getComputedStyle(e).gridTemplateColumns.split(" ").length')==3
  assert page.locator('main').evaluate('(e)=>e.scrollWidth<=e.clientWidth')
  for view in ['bft','bftheader','bftfooter','cameras','cameraheader','uav','uavheader']:
   state[0]=view;page.evaluate('s=>Fieldlink.render(s)',state)
   assert page.locator('body').evaluate('(e)=>getComputedStyle(e).backgroundColor')=='rgba(0, 0, 0, 0)',view
  assert not errors,errors
  page.close()
 browser.close()
print('PASS: unchanged tablet protocol, alternate home layout and native map/feed transparency at three sizes')
