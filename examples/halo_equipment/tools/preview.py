"""Render layout previews from the same geometry and textures used by the addon.
These are browser design previews, not evidence of Arma runtime behavior.
"""
from pathlib import Path
import json
from playwright.sync_api import sync_playwright
from PIL import Image, ImageDraw, ImageFont

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'previews'
styles=json.loads((OUT/'layouts.json').read_text())
CSS='''*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 40% 50%,#304344,#0b161c);color:#deece9;font-family:Arial,sans-serif}#scene{position:relative;width:1920px;height:1080px;overflow:hidden}.grid{position:absolute;inset:0;background-image:linear-gradient(#99ccbb08 1px,transparent 1px),linear-gradient(90deg,#99ccbb08 1px,transparent 1px);background-size:60px 60px}.note{position:absolute;top:25px;left:60px;font:14px monospace;color:#849f9b;letter-spacing:3px}.panel{position:absolute}.panel>img{position:absolute;width:100%;height:100%}.c{position:absolute;display:flex;align-items:center;justify-content:center;white-space:nowrap;font-size:20px;background:#1e333b;border:1px solid #4a6268;border-radius:2px}.readout{position:absolute;font-family:Consolas,monospace;font-size:28px;line-height:1.5}.readout small{font-size:19px;color:#a9bdbd}.title{position:absolute;left:12%;top:7.5%;width:76%;font-size:26px;font-weight:bold;letter-spacing:2px}.aux{position:absolute;left:65%;top:11%;width:32.5%;height:79%;}.aux img{position:absolute;width:100%;height:100%}.inner{position:absolute;left:7%;top:12%;width:86%;height:78%;font-size:20px}.inner h2{font-size:24px;letter-spacing:2px}.tabs{display:flex;gap:9px;margin:24px 0}.tabs span{background:#183b3e;padding:13px;font-size:18px;flex:1}.row{display:grid;grid-template-columns:1.7fr 1fr .75fr .75fr;gap:12px;align-items:center;border-bottom:1px solid #335052;padding:24px 0}.row small{color:#a0b7b7}.set{background:#17343a;padding:10px;text-align:center}.foot{position:absolute;bottom:4%;width:100%;display:flex;justify-content:space-between}.foot span{background:#183b3e;padding:14px 30px}'''
def rect(r):return f'left:{r[0]*100}%;top:{r[1]*100}%;width:{r[2]*100}%;height:{r[3]*100}%;'
def image(kind):return (ROOT/f'addons/main/ui/{kind}.png').as_uri()
def programmer():
 return f'''<div class="aux"><img src="{image('programmer')}"><div class="inner"><h2>COMSEC / RADIO PROGRAMMER</h2><small>SHORT RANGE / CHANNEL PLAN</small><div class="tabs"><span>FREQUENCIES</span><span>CHANNELS</span><span>AUDIO</span></div><div class="row"><small>CHANNEL</small><small>FREQ</small><small>PRI</small><small>ADD</small></div>'''+''.join(f'<div class="row"><span>{name}</span><span>{freq}</span><span class="set">SET</span><span class="set">SET</span></div>' for name,freq in [('ALPHA','125.0'),('BRAVO','135.0'),('COMMAND','150.0')])+'''<div class="foot"><span>PREVIOUS</span><small>1 / 1</small><span>NEXT</span></div></div></div>'''
with sync_playwright() as p:
 browser=p.chromium.launch()
 page=browser.new_page(viewport={'width':1920,'height':1080},device_scale_factor=1,reduced_motion='reduce')
 for style,d in styles.items():
  for band in ['SR','LR']:
   html=f'<style>{CSS}</style><div id="scene"><div class="grid"></div><div class="note">FIELDLINK / HALO EQUIPMENT / DESIGN PREVIEW</div><div class="panel" style="{rect(d["panel"])}"><img src="{image(style)}"><div class="title">{d["title"]} / {band}</div>'
   freq,add=('125.0','135.0') if band=='SR' else ('70.0','60.0')
   html+=f'<div class="readout" style="{rect(d["screen"])}color:{d["accent"]}">&gt; PRI {freq} MHz<br> ADD {add} MHz<br><small>CLEAR / VOL 7 / FREQ INPUT</small></div>'
   html+=f'<div class="c" style="{rect(d["entry"])}font-size:30px;justify-content:flex-start;padding-left:15px;background:#0e222c">{freq}</div>'
   for action,r in d['buttons'].items():
    label={'primary':'PRI','additional':'ADD','code':'CODE','enter':'ENT','clear':'CLR','up':'CH +','down':'CH -','volume':'VOL - / +','radio':'RADIO','protect':'LOCK'}.get(action,action)
    html+=f'<div class="c" style="{rect(r)}">{label}</div>'
   html+=f'<div class="c" style="{rect(d["ear"])}font-size:18px">EAR / BOTH</div><div class="c" style="{rect(d["speaker"])}font-size:18px">HEADSET</div></div>'+programmer()+'</div>'
   (OUT/f'{style}_{band.lower()}.html').write_text(html)
   page.goto((OUT/f'{style}_{band.lower()}.html').as_uri());page.screenshot(path=str(OUT/f'{style}_{band.lower()}.png'))
 # Actual generated tablet document, with mock state only.
 page.set_viewport_size({'width':1280,'height':800})
 page.goto((ROOT/'addons/main/ui/tablet.html').as_uri())
 state=['home','Battlefield Commander',[],[['bft']*6,True,True,True,True,True,6],[],[],6,'Infantry',['home','bft','settings','messages','mysquad','intel','opboard','orbat','support'],[],'Battlefield Commander',False,True,False,['',[]],[['','Built-in appearance']]]
 page.evaluate('s=>Fieldlink.render(s)',state)
 page.screenshot(path=str(OUT/'tablet_screen.png'))
 # Match the tablet's existing browser rectangle inside the new frame.
 page.set_viewport_size({'width':1920,'height':1080})
 page.set_content(f'<style>{CSS}</style><div id="scene"><div class="grid"></div><div class="note">FIELDLINK / UNSC TACPAD / DESIGN PREVIEW</div><img style="position:absolute;left:15%;top:3%;width:70%;height:94%" src="{image("tablet")}"><img style="position:absolute;left:19.8%;top:12.5%;width:60.4%;height:73%" src="{(OUT/"tablet_screen.png").as_uri()}"></div>')
 page.screenshot(path=str(OUT/'tablet.png'))
 page.set_content(f'<style>{CSS}</style><div id="scene"><div class="grid"></div><div class="note">FIELDLINK / SIGNAL RECON / DESIGN PREVIEW</div><div class="panel" style="left:30%;top:5%;width:40%;height:90%"><img src="{image("signal")}"><div class="inner" style="left:20%;width:60%;top:17%"><h2>SIGNAL TOOL</h2><small>RECON / HOME</small><div class="tabs"><span>SIGNAL RECON</span></div><div class="tabs"><span>RESCUE BEACONS</span></div><div class="tabs"><span>FIELD ACCESS</span></div><p style="color:#9bbaaf;line-height:1.7">Native Fieldlink detection,<br>rescue and access controls.</p><div class="foot"><span>SIZE</span><span>PIN</span><span>CLOSE</span></div></div></div></div>')
 page.screenshot(path=str(OUT/'signal.png'))
 browser.close()
names=[('odst_sr','ODST WRIST / SR + LR'),('spartan_sr','SPARTAN HELMET / SR + LR'),('marine_sr','MARINE HANDHELD / SR + LR'),('tablet','UNSC TACPAD'),('signal','SIGNAL RECON TOOL')]
sheet=Image.new('RGB',(1600,1520),'#09131a');draw=ImageDraw.Draw(sheet)
font=ImageFont.truetype('C:/Windows/Fonts/consola.ttf',24)
for i,(name,label) in enumerate(names):
 x=(i%2)*800;y=(i//2)*490
 draw.text((x+25,y+20),label,font=font,fill='#d7e8dc')
 im=Image.open(OUT/f'{name}.png').convert('RGB').resize((780,439))
 sheet.paste(im,(x+10,y+55))
draw.text((825,1020),'COMSEC PROGRAMMER',font=font,fill='#d7e8dc')
im=Image.open(OUT/'odst_sr.png');im=im.crop((1240,100,1880,1000));im.thumbnail((650,410));sheet.paste(im.convert('RGB'),(870,1070))
draw.text((30,1490),'DESIGN PREVIEWS / EXISTING FIELDLINK WORLD MODELS / NOT IN-GAME CAPTURES',font=ImageFont.truetype('C:/Windows/Fonts/consola.ttf',17),fill='#9bb2b4')
sheet.save(OUT/'equipment-overview.jpg',quality=93)
print('Rendered six radio variants, actual tablet HTML and equipment overview.')
