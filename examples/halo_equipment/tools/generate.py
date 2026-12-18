"""Generate original UI artwork, item classes and the protocol-preserving tablet skin.
Requires Python, Playwright Chromium and HEMTT. No external artwork downloads.
"""
from pathlib import Path
import hashlib, json, subprocess
from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
ADDON = ROOT / 'addons/main'
UI = ADDON / 'ui'
PBO = r'\z\ib_halo\addons\main'
def convert(src, dest):
 # Replace only this generator's named artifact, after successful conversion.
 temporary=dest.with_name(dest.stem+'_generated.paa')
 temporary.unlink(missing_ok=True)
 subprocess.run(['hemtt','utils','paa','convert',str(src),str(temporary)],check=True)
 temporary.replace(dest)
STYLES = {
 'odst': dict(title='ODST / WRIST COMMS', accent='#f5bb64', panel=[.035,.20,.55,.65], screen=[.12,.20,.76,.17], entry=[.12,.405,.76,.065], ear=[.12,.88,.36,.045], speaker=[.52,.88,.36,.045]),
 'spartan': dict(title='MJOLNIR / COMMS LINK', accent='#80e8ef', panel=[.035,.075,.56,.85], screen=[.10,.23,.46,.20], entry=[.10,.46,.46,.065], ear=[.10,.55,.22,.045], speaker=[.34,.55,.22,.045]),
 'marine': dict(title='UNSC / FIELD RADIO', accent='#c9dc9f', panel=[.12,.045,.39,.91], screen=[.13,.19,.74,.14], entry=[.13,.35,.74,.05], ear=[.13,.92,.34,.035], speaker=[.51,.92,.36,.035]),
}
DIGITS=['1','2','3','4','5','6','7','8','9','.','0','protect']
ACTIONS=['primary','additional','code','enter','clear','up','down','volume','radio']
LABELS={'primary':'PRI','additional':'ADD','code':'CODE','enter':'ENT','clear':'CLR','up':'CH +','down':'CH -','volume':'VOL - / +','radio':'RADIO','protect':'LOCK'}
for style,d in STYLES.items():
 b={}
 if style=='odst':
  for i,a in enumerate(DIGITS):b[a]=[.12+(i%3)*.12,.54+(i//3)*.078,.10,.064]
  for i,a in enumerate(ACTIONS):b[a]=[.53+(i%3)*.12,.54+(i//3)*.104,.10,.080]
 elif style=='spartan':
  for i,a in enumerate(DIGITS):b[a]=[.10+(i%6)*.135,.72+(i//6)*.085,.115,.065]
  for i,a in enumerate(ACTIONS):b[a]=[.62+(i%3)*.11,.25+(i//3)*.115,.10,.085]
 else:
  for i,a in enumerate(DIGITS):b[a]=[.24+(i%3)*.18,.59+(i//3)*.078,.15,.06]
  for i,a in enumerate(ACTIONS[:6]):b[a]=[.13+(i%3)*.26,.425+(i//3)*.075,.22,.058]
  b['down']=[.04,.73,.15,.06];b['volume']=[.04,.65,.15,.06];b['radio']=[.81,.65,.15,.06]
 d['buttons']=b
 for key,r in list(b.items())+[(k,d[k]) for k in ['screen','entry','ear','speaker']]:
  assert min(r)>=0 and r[0]+r[2]<=1 and r[1]+r[3]<=1,(style,key,r)

def shell(kind, accent):
 a=accent
 if kind=='odst':
  shape='<rect x="35" y="0" width="175" height="1024" rx="20" fill="#171c20"/><rect x="815" y="0" width="175" height="1024" rx="20" fill="#171c20"/>'
  shape+=''.join(f'<path d="M40 {y}H205 M820 {y}H985" stroke="#3d4245" stroke-width="8"/>' for y in range(20,1024,38))
  shape+='<path d="M62 60 L930 60 988 130 988 900 930 975 62 975 30 925 30 110Z" fill="url(#metal)" stroke="#737b7e" stroke-width="5"/>'
 elif kind=='spartan':
  shape='<path d="M8 80 L205 25 815 25 1016 80 985 925 830 1008 193 1008 40 925Z" fill="#0a202bcf" stroke="#3b777c" stroke-width="3"/>'
  shape+='<path d="M45 180 L45 110 220 60 M980 180 L980 110 805 60 M45 810 L65 920 220 975 M980 810 L960 920 805 975" fill="none" stroke="'+a+'" stroke-width="8"/>'
  shape+='<path d="M275 72 H750 L700 105 H320Z" fill="#cda65b" opacity=".8"/>'
 else:
  shape='<path d="M65 40 H959 L1000 90 V934 L950 990 H74 L24 934 V90Z" fill="url(#metal)" stroke="#677464" stroke-width="6"/>'
  shape+='<path d="M70 98H954M70 920H954" stroke="#75816e" stroke-width="10"/>'
  shape+=''.join(f'<path d="M{85+i*23} 115v40" stroke="#0a1112" stroke-width="9"/>' for i in range(38))
 # Screen/control recess, original vector artwork, no franchise logo assets.
 shape+='<path d="M95 175H930V912H95Z" fill="#080f15" stroke="#33434a" stroke-width="3"/>'
 shape+=f'<path d="M95 165H660" stroke="{a}" stroke-width="6"/>'
 shape+=''.join(f'<circle cx="{x}" cy="{y}" r="9" fill="#060b0d" stroke="#788287" stroke-width="2"/><path d="M{x-5} {y}h10" stroke="#a1aaad"/>' for x,y in [(65,115),(960,115),(65,935),(960,935)])
 if kind in ['tablet','programmer','signal']:
  shape=f'<path d="M45 16H979L1012 50V974L979 1008H45L12 974V50Z" fill="url(#metal)" stroke="#77917b" stroke-width="5"/><path d="M70 80H954V875H70Z" fill="#08151b" stroke="{a}" stroke-width="2"/>'
  shape+=f'<text x="74" y="57" fill="{a}" font-family="monospace" font-size="22" letter-spacing="5">UNSC / {kind.upper()}</text>'
  if kind=='tablet':
   for i in range(6):
    x=(.243+i*.057)*1024
    shape+=f'<rect x="{x}" y="902" width="48" height="46" rx="3" fill="#243638" stroke="#708575"/><text x="{x+24}" y="933" text-anchor="middle" fill="#cad9c9" font-family="monospace" font-size="20">F{i+1}</text>'
  else:
   shape+='<text x="512" y="967" text-anchor="middle" fill="#7b9994" font-family="monospace" font-size="16" letter-spacing="4">FIELDLINK / EQUIPMENT EXAMPLE</text>'
 return '<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024"><defs><linearGradient id="metal" x2="1" y2="1"><stop stop-color="#364545"/><stop offset=".48" stop-color="#1c292c"/><stop offset="1" stop-color="#101a1d"/></linearGradient></defs>'+shape+'</svg>'

families=[]
for style in STYLES:
 for band,base in [('sr','fieldlink_radio_152'),('lr','fieldlink_radio_lr')]:
  families.append((f'ib_halo_{style}_{band}',base,style,f'{style.upper()} '+{'odst':'Wrist','spartan':'Helmet','marine':'Handheld'}[style]+f' Radio ({band.upper()})'))
items=[f[0] for f in families]+['ib_halo_tablet','ib_halo_programmer','ib_halo_signal']
cfg='''#include "script_component.hpp"
class CfgPatches {class ib_halo_main {
 name = "Fieldlink Halo Equipment Example";author = "Ironburrow Studios";requiredVersion = 2.20;
 requiredAddons[] = {"fieldlink_main","fieldlink_short_range","fieldlink_long_range","fieldlink_tablet","fieldlink_jamming","cba_common"};
 units[] = {};weapons[] = {'''+','.join('"'+x+'"' for x in items)+'''};
 versionAr[] = {MAJOR,MINOR,PATCH,BUILD};
};};
class CfgFunctions {class ib_halo {class main {
 class layout {file = "\\z\\ib_halo\\addons\\main\\fn_layout.sqf";};
 class render {file = "\\z\\ib_halo\\addons\\main\\fn_render.sqf";};
 class cleanup {file = "\\z\\ib_halo\\addons\\main\\fn_cleanup.sqf";};
};};};
class CfgFieldlinkUIProviders {
'''
for style in [*STYLES,'equipment']:
 cfg+=f' class ib_halo_{style} {{apiVersion=1;displayName="UNSC / {style.upper()}";\n'
 for screen in ['SR','LR','Programmer','Tablet','SignalTool']:
  cfg+=f'  class {screen} {{layoutFunction="ib_halo_fnc_layout";unloadFunction="ib_halo_fnc_cleanup";'
  if screen=='Tablet':cfg+=f'document="{PBO}\\ui\\tablet.html";'
  cfg+='};\n'
 cfg+=' };\n'
cfg+='};\nclass CfgWeapons {\n class fieldlink_radio_152;class fieldlink_radio_lr;class fieldlink_tablet;class fieldlink_radio_programmer;class fieldlink_signal_detector;\n'
for cls,base,style,label in families:
 cfg+=f''' class {cls}: {base} {{
 displayName="{label}";descriptionShort="{label}. Original Halo-inspired interface, Fieldlink audio and existing world model.";
 fieldlink_radios_family="{cls}";fieldlink_uiProvider="ib_halo_{style}";ib_halo_style="{style}";
 baseWeapon="{cls}";ace_arsenal_uniqueBase="{cls}";picture="{PBO}\\ui\\{style}_icon.paa";
 }};
'''
for suffix,base,label in [('tablet','fieldlink_tablet','UNSC TACPAD'),('programmer','fieldlink_radio_programmer','UNSC COMSEC Programmer'),('signal','fieldlink_signal_detector','UNSC Signal Recon Tool')]:
 cfg+=f' class ib_halo_{suffix}: {base} {{scope=2;scopeArsenal=2;displayName="{label}";fieldlink_uiProvider="ib_halo_equipment";picture="{PBO}\\ui\\{suffix}_icon.paa";}};\n'
cfg+=' #include "instances.hpp"\n};\n'
(ADDON/'config.cpp').write_text(cfg)
instances='// Generated hidden radio identities. Six independent families, 256 each.\n'
for cls,base,style,label in families:
 for i in range(1,257):instances+=f'class {cls}_{i}: {cls} {{scope=1;scopeArsenal=0;displayName="{label} - {i}";}};\n'
(ADDON/'instances.hpp').write_text(instances)
(ADDON/'layouts.sqf').write_text('// Generated by tools/generate.py.\ncreateHashMapFromArray '+json.dumps([[style,[d['title'],d['accent'],d['panel'],d['screen'],d['entry'],d['ear'],d['speaker'],[[a,LABELS.get(a,a),r] for a,r in d['buttons'].items()]]] for style,d in STYLES.items()])+"\n")
(ROOT/'previews/layouts.json').write_text(json.dumps(STYLES,indent=2))
stock=REPO/'addons/tablet/ui/tablet.html'
text=stock.read_text()
skin=(ADDON/'tablet.css').read_text()
(UI/'tablet.html').write_text(text.replace('</head>','<style>'+skin+'</style></head>',1))
(ROOT/'TABLET-SOURCE.txt').write_text(f'Fieldlink tablet.html SHA256 {hashlib.sha256(stock.read_bytes()).hexdigest()}\nSource: ../../addons/tablet/ui/tablet.html\nGenerated by tools/generate.py, preserving browser protocol.\n')
with sync_playwright() as p:
 browser=p.chromium.launch()
 page=browser.new_page(viewport={'width':1024,'height':1024},device_scale_factor=1)
 for kind in [*STYLES,'tablet','programmer','signal']:
  svg=shell(kind,STYLES.get(kind,{}).get('accent','#aee36e'))
  (UI/f'{kind}.svg').write_text(svg)
  page.set_content('<style>html,body{margin:0;background:transparent}</style>'+svg)
  page.screenshot(path=str(UI/f'{kind}.png'),omit_background=True)
  convert(UI/f'{kind}.png',UI/f'{kind}.paa')
  from PIL import Image,ImageDraw
  im=Image.open(UI/f'{kind}.png').resize((256,256))
  # Inventory icon retains the recognizable device silhouette with a readable identifier.
  draw=ImageDraw.Draw(im);draw.rectangle((12,104,244,152),fill='#08151b');draw.text((24,120),kind.upper(),fill='#d5efda')
  im.save(UI/f'{kind}_icon.png')
  convert(UI/f'{kind}_icon.png',UI/f'{kind}_icon.paa')
 browser.close()
print('Generated 9 public items, 1536 radio identities, six original device textures and tablet document.')
