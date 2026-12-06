"""Original editable SVG graphics and PNG exports. Python 3 + Pillow, Node + resvg.
Run from any directory: py assets/source-files/build_graphics.py
"""
import pathlib,json,math,base64,subprocess,html,shutil,re,sys
from PIL import Image,ImageDraw,ImageFont
ROOT=pathlib.Path(__file__).resolve().parents[2];A=ROOT/'assets'
for folder in ['branding','game-icons','thumbnails','banners','ui-icons','rarity','source-files','branding/contact-sheets']: (A/folder).mkdir(parents=True,exist_ok=True)
jobs=[];manifest=[]
INK='#14273e';PAPER='#f4f8ff';TEAL='#43d6c3';GOLD='#ffc65a';CORAL='#ff856b'
def svg(body,w=64,h=64,defs=''):
 return f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><defs>{defs}</defs>{body}</svg>'
def path(d,**attrs):return '<path d="'+d+'" '+ ' '.join(f'{k.replace("_","-")}="{v}"' for k,v in attrs.items())+'/>'
def rect(x,y,w,h,r=3,fill=None):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}"'+(f' fill="{fill}"' if fill else '')+'/>'
def circle(x,y,r,fill=None):return f'<circle cx="{x}" cy="{y}" r="{r}"'+(f' fill="{fill}"' if fill else '')+'/>'
def poly(points):return '<polygon points="'+points+'"/>'
def text(x,y,t,size=32,fill=PAPER,anchor='start',font='Arial Black'):
 return f'<text x="{x}" y="{y}" font-family="{font},Arial,sans-serif" font-size="{size}" font-weight="900" fill="{fill}" text-anchor="{anchor}">{html.escape(t)}</text>'
def group(body,transform):return f'<g transform="{transform}">{body}</g>'
def save(name,body,w,h,folder,status='review',system='',width=None):
 source=A/folder/(name+'.svg');output=A/folder/(name+'.png');source.write_text(svg(body,w,h),encoding='utf8');jobs.append({'source':str(source),'output':str(output),'width':width or w})
 manifest.append({'name':name,'purpose':folder,'source':str(source.relative_to(ROOT)).replace('\\','/'),'export':str(output.relative_to(ROOT)).replace('\\','/'),'dimensions':[width or w,round(h*(width or w)/w)],'format':'PNG (SVG source)','method':('native project-mesh render with original SVG composition' if folder in ['thumbnails','banners','game-icons'] else 'original procedural vector'),'system':system,'approval':status,'robloxAssetId':None,'testedInGame':False})
 return source
G={}
G['paw']=''.join(circle(x,y,r) for x,y,r in [(17,22,6),(28,15,6),(41,17,6),(49,28,5)])+path('M17 43 Q19 34 29 31 Q37 28 44 39 Q51 51 40 52 L29 49 Q12 56 17 43Z')
G['heart']=path('M32 53 L12 33 C-2 15 17 4 32 20 C47 4 66 15 52 33Z')
G['bolt']=poly('36,5 13,35 29,35 24,59 53,25 36,25')
G['dumbbell']=rect(12,26,40,12,3)+rect(7,17,10,30,3)+rect(47,17,10,30,3)+rect(17,21,7,22,2)+rect(40,21,7,22,2)
G['shield']=path('M32 6 L53 15 L50 37 Q46 50 32 58 Q18 50 14 37 L11 15Z')
G['star']=poly('32,5 40,23 59,25 45,39 49,58 32,48 15,58 19,39 5,25 24,23')
G['trophy']=path('M20 9 H44 V29 Q44 42 32 44 Q20 42 20 29Z')+path('M20 16 H8 V23 Q8 34 22 34 M44 16 H56 V23 Q56 34 42 34 M32 44 V53',fill='none')+rect(21,52,22,6,2)
G['lock']=rect(13,27,38,30,5)+path('M22 27 V18 Q22 6 32 6 Q42 6 42 18 V27',fill='none')+circle(32,40,3,fill=PAPER)+path('M32 42 V48',fill='none')
G['unlock']=rect(13,27,38,30,5)+path('M22 27 V18 Q22 6 32 6 Q42 6 42 18',fill='none')+circle(32,40,3,fill=PAPER)
G['check']=path('M10 31 L25 47 L55 15',fill='none',stroke_width='8')
G['cross']=path('M16 16 L48 48 M48 16 L16 48',fill='none',stroke_width='8')
G['ring']=poly('7,24 32,12 57,24 32,39')+path('M7 24 V45 L32 57 L57 45 V24 M32 39 V57 M7 32 L32 44 L57 32',fill='none')+path('M7 20 V36 M57 20 V36 M32 8 V21',fill='none')
G['eye']=path('M5 32 Q32 4 59 32 Q32 60 5 32Z')+circle(32,32,10,fill=PAPER)+circle(32,32,4)
G['clock']=circle(32,34,22)+path('M32 20 V34 L42 40 M25 5 H39 M32 5 V12',fill='none')
G['spark']=poly('32,4 38,22 55,13 46,29 61,35 43,40 48,57 32,46 18,59 20,42 3,34 21,27 14,11 28,21')
G['sword']=path('M16 49 L44 10 L55 8 L55 19 L23 48Z')+path('M11 38 L28 55 M12 51 L7 57',fill='none',stroke_width='6')
G['arrows']=path('M12 21 H49 M39 11 L50 21 L39 31 M52 43 H15 M25 33 L14 43 L25 53',fill='none',stroke_width='6')
G['flame']=path('M32 5 Q31 22 44 26 Q48 19 46 15 Q63 34 52 49 Q38 65 20 54 Q4 44 17 24 Q17 35 23 34 Q20 17 32 5Z')
G['gem']=poly('17,9 47,9 59,25 32,57 5,25')+path('M5 25 H59 M17 9 L24 25 L32 57 L40 25 L47 9 M24 25 L32 9 L40 25',fill='none',stroke_width='2.5')
G['coin']=circle(32,32,25)+circle(32,32,18,fill='none')+group(G['paw'],'translate(17 16) scale(.48)')
G['rank']=poly('10,15 32,5 54,15 54,27 32,17 10,27')+poly('10,36 32,26 54,36 54,48 32,58 10,48')
G['xp']=group(G['star'],'translate(3 0) scale(.85)')+path('M43 39 V59 M33 49 H53',fill='none',stroke_width='5')
G['evolve']=group(G['paw'],'translate(1 13) scale(.65)')+path('M42 51 V11 M31 22 L42 10 L53 22',fill='none',stroke_width='5')
G['rebirth']=path('M13 21 A22 22 0 1 1 11 43 M13 7 V23 H28',fill='none',stroke_width='6')+group(G['paw'],'translate(18 20) scale(.45)')
G['globe']=circle(32,32,25)+path('M7 32 H57 M12 19 H52 M12 45 H52 M32 7 C14 19 14 45 32 57 C50 45 50 19 32 7Z',fill='none',stroke_width='2.5')
G['treadmill']=path('M8 40 L42 34 L57 43 L23 52Z')+path('M14 39 V17 H39 L44 35 M14 17 L25 22 H45',fill='none',stroke_width='4')+rect(20,8,24,12,2)+path('M18 42 L46 39 M23 46 L51 43',fill='none',stroke_width='2')
G['bed']=rect(8,31,48,20,4)+rect(12,24,17,12,3)+path('M8 22 V57 M56 28 V57 M9 42 H56',fill='none',stroke_width='4')
G['bag']=rect(12,21,40,36,6)+path('M23 21 V15 Q32 4 41 15 V21',fill='none')+rect(20,36,24,14,3)
G['shirt']=poly('20,8 27,13 37,13 44,8 59,23 49,34 44,28 44,57 20,57 20,28 15,34 5,23')
G['crown']=poly('7,17 21,29 32,9 43,29 57,17 50,51 14,51')+rect(14,47,36,9,2)
G['aura']=circle(32,32,23,fill='none')+group(G['paw'],'translate(13 13) scale(.6)')+path('M8 7 L13 13 M52 7 L47 13 M7 51 L13 47 M56 51 L50 47',fill='none',stroke_width='3')
G['crate']=poly('8,17 32,6 56,17 56,48 32,59 8,48')+path('M8 17 L32 28 L56 17 M32 28 V59 M20 12 L44 23 V40 L35 44',fill='none')
G['book']=path('M6 12 Q21 7 32 17 Q43 7 58 12 V53 Q43 48 32 57 Q21 48 6 53Z')+path('M32 17 V57 M13 23 L25 27 M13 34 L25 38 M39 27 L51 23',fill='none',stroke_width='2.5')
G['wheel']=circle(32,32,25)+''.join(path(f'M32 32 L{32+24*math.cos(i*math.pi/4):.1f} {32+24*math.sin(i*math.pi/4):.1f}',fill='none',stroke_width='2') for i in range(8))+circle(32,32,7,fill=PAPER)+poly('25,3 39,3 32,16')
G['gift']=rect(9,26,46,31,3)+rect(6,20,52,11,3)+path('M32 20 V57 M32 20 C5 21 14 -1 27 9 L32 20 C59 21 50 -1 37 9Z',fill='none')
G['calendar']=rect(9,13,46,43,4)+path('M9 26 H55 M20 6 V20 M44 6 V20',fill='none',stroke_width='4')+group(G['check'],'translate(18 28) scale(.45)')
G['shop']=rect(10,26,44,30,3)+path('M5 25 L13 8 H51 L59 25 Q54 34 46 27 Q39 34 32 27 Q25 34 18 27 Q10 34 5 25Z')+rect(28,38,15,18,2,fill=PAPER)
G['gear']=poly('26,5 38,5 41,14 50,13 57,24 51,32 57,40 50,51 41,50 38,59 26,59 23,50 14,51 7,40 13,32 7,24 14,13 23,14')+circle(32,32,10,fill=PAPER)
G['home']=poly('5,29 32,6 59,29 51,29 51,57 13,57 13,29')+rect(26,36,13,21,2,fill=PAPER)
G['podium']=rect(5,35,18,22,2)+rect(23,22,18,35,2)+rect(41,42,18,15,2)+group(G['star'],'translate(20 0) scale(.38)')
G['info']=circle(32,32,25)+circle(32,20,3,fill=PAPER)+path('M32 30 V46',fill='none',stroke_width='6',stroke=PAPER)
G['help']=circle(32,32,25)+path('M23 23 Q24 13 34 15 Q47 18 38 28 Q32 32 32 37 M32 46 V47',fill='none',stroke=PAPER,stroke_width='5')
G['back']=path('M51 32 H12 M28 14 L10 32 L28 50',fill='none',stroke_width='7')
G['search']=circle(27,27,18,fill='none')+path('M40 40 L57 57',fill='none',stroke_width='7')
G['filter']=poly('6,10 58,10 38,34 38,53 26,59 26,34')
G['sound']=poly('7,25 19,25 35,12 35,52 19,39 7,39')+path('M43 23 Q53 32 43 41 M49 14 Q66 32 49 50',fill='none')
G['music']=path('M25 42 V12 L53 6 V36 M25 22 L53 16',fill='none',stroke_width='5')+circle(17,46,9)+circle(45,40,9)
def combine(a,b):return group(G[a],'translate(0 0) scale(.78)')+group(G[b],'translate(33 33) scale(.46)')
categories={
'statistics':{'speed':'bolt','force':'dumbbell','health':'heart','companionship':('paw','heart')},
'progression':{'money':'coin','rank':'rank','experience':'xp','animal-evolution':'evolve','animal-unlock':('paw','unlock'),'rebirth':'rebirth','victory':'trophy','defeat':('shield','cross'),'win-streak':('flame','trophy'),'global-ranking':('globe','rank')},
'combat':{'attack':'sword','fight':('sword','spark'),'challenge':'arrows','clash':'spark','cancellation':('shield','cross'),'damage':('heart','bolt'),'health-recovery':('heart','xp'),'attack-cooldown':'clock','arena':'ring','spectate':'eye'},
'training':{'treadmill':'treadmill','weights':'dumbbell','speed-training':('treadmill','bolt'),'force-training':('dumbbell','paw'),'health-training':('dumbbell','heart'),'companionship-training':('paw','heart'),'afk-zone':'bed','training-bonus':('treadmill','star')},
'collection':{'animals':'paw','skins':'shirt','pets':('paw','paw'),'inventory':'bag','accessories':'crown','auras':'aura','crates':'crate','collection-book':'book','locked-item':'lock','unlocked-item':'unlock','equipped-item':'check','favorite-item':'star'},
'events':{'daily-wheel':'wheel','daily-reward':'calendar','rampage':'flame','event-countdown':('clock','flame'),'event-rewards':'gift','rare-reward':'gem'},
'navigation':{'shop':'shop','settings':'gear','home':'home','leaderboard':'podium','information':'info','help':'help','close':'cross','back':'back','search':'search','filter':'filter','sound':'sound','music':'music','reduced-effects':('spark','shield')}}
colors={'statistics':TEAL,'progression':GOLD,'combat':CORAL,'training':TEAL,'collection':'#b798ff','events':GOLD,'navigation':'#a9d8ed'}
icon_entries=[]
for category,items in categories.items():
 for name,glyph in items.items():
  body=combine(*glyph) if isinstance(glyph,tuple) else G[glyph];color=colors[category]
  variants=['normal','mono']+(['selected','hovered','pressed','disabled','locked','unlocked','active','inactive'] if category=='statistics' else [])
  for state in variants:
   fill='none' if state=='mono' else '#7c8b9a' if state in ['disabled','inactive'] else 'url(#paint)';stroke=PAPER if state=='mono' else INK
   defs=f'<defs><linearGradient id="paint" x2=".25" y2="1"><stop stop-color="{PAPER}"/><stop offset=".3" stop-color="{color}"/><stop offset="1" stop-color="{color}"/></linearGradient></defs>'
   back=''
   if state in ['selected','active','hovered']:back=rect(2,2,60,60,14,fill=INK)+f'<rect x="3" y="3" width="58" height="58" rx="13" fill="none" stroke="{color}" stroke-width="2"/>'
   transform='translate(7 7) scale(.78)' if back else 'translate(3 3) scale(.9)'
   if state=='pressed':transform='translate(7 9) scale(.78)'
   content=re.sub(r'<[^>]+>', lambda m: m[0].replace('fill="none"', f'fill="none" stroke="{PAPER if state=="mono" else color}"') if 'stroke=' not in m[0] else m[0], body)
   if state=='mono':content=content.replace(f'fill="{PAPER}"','fill="none"').replace(f'stroke="{PAPER}"','stroke="white"')
   art=defs+back+f'<g fill="{fill}" stroke="{stroke}" stroke-width="3.3" stroke-linejoin="round" stroke-linecap="round">'+group(content,transform)+'</g>'
   if state in ['locked','unlocked']:art+=f'<g fill="{GOLD}" stroke="{INK}" stroke-width="4">'+group(G['lock' if state=='locked' else 'unlock'],'translate(36 36) scale(.42)')+'</g>'
   save(name+'__'+state,art,64,64,'ui-icons',system=category,width=128)
  icon_entries.append((name,category))

# Seven rarity treatments: silhouette + Roman numeral + full name, never color alone.
rarities=[('common','#b7c6d5','I',4),('uncommon','#7dddac','II',5),('rare','#61bcff','III',6),('epic','#bb91ff','IV',7),('legendary',GOLD,'V',8),('mythical',CORAL,'VI',10),('rebirth-exclusive',TEAL,'VII',12)]
for name,color,numeral,sides in rarities:
 points=' '.join(f'{128+103*math.sin(i*math.tau/sides):.1f},{128-103*math.cos(i*math.tau/sides):.1f}' for i in range(sides))
 badge=f'<polygon points="{points}" fill="{INK}" stroke="{color}" stroke-width="12"/>'+text(128,150,numeral,75,color,'middle')
 save(name+'__badge',badge,256,256,'rarity',system=name)
 for treatment in ['card','border','glow','unlock','reveal','indicator']:
  base=f'<rect x="10" y="10" width="300" height="400" rx="26" fill="{INK if treatment in ["card","reveal"] else "none"}" stroke="{color}" stroke-width="6"/>'
  if treatment in ['card','reveal']:base+=f'<path d="M13 283 L307 70 V100 L13 313Z" fill="{color}" opacity=".12"/>'+text(160,363,name.replace('-',' ').upper(),18,color,'middle')+text(160,392,numeral,18,PAPER,'middle')
  if treatment in ['glow','unlock','reveal']:
   base+=f'<circle cx="160" cy="182" r="100" fill="none" stroke="{color}" stroke-width="16" opacity=".15"/><circle cx="160" cy="182" r="75" fill="none" stroke="{color}" stroke-width="4" opacity=".6"/>'
  if treatment in ['unlock','indicator']:base+=group(badge,'translate(96 112) scale(.5)')
  save(name+'__'+treatment,base,320,420,'rarity',system=name)

# Three provisional, editable wordmarks.
for index in range(3):
 if index==0:
  body=f'<g fill="{TEAL}" stroke="{INK}" stroke-width="3">'+group(G['paw'],'translate(20 30) scale(3.2)')+'</g>'+text(245,125,'BEAST',110,GOLD)+text(250,210,'EVOLUTION',62,PAPER)
 elif index==1:
  body=f'<path d="M25 25 H900 L860 245 H5Z" fill="{INK}" stroke="{TEAL}" stroke-width="7"/>'+text(65,128,'BEAST',112,PAPER)+text(72,216,'EVOLUTION',65,GOLD)+f'<g fill="{CORAL}" stroke="{INK}" stroke-width="2">'+group(G['evolve'],'translate(675 45) scale(2.8)')+'</g>'
 else:
  body=f'<path d="M30 35 L205 15 L235 210 L130 265 L15 210Z" fill="{INK}" stroke="{GOLD}" stroke-width="8"/>'+f'<g fill="{TEAL}" stroke="{INK}" stroke-width="3">'+group(G['paw'],'translate(50 55) scale(2.6)')+'</g>'+text(270,132,'BEAST',110,PAPER)+text(275,218,'EVOLUTION',62,GOLD)
 save('logo_'+str(index+1)+'_provisional',body,940,280,'branding',status='provisional name; owner approval required',width=1880)

def embed(p,w,h):return f'<image width="{w}" height="{h}" href="data:image/png;base64,{base64.b64encode(p.read_bytes()).decode()}"/>'
titles=['TINY TO TITAN','THE CLASH MOMENT','TRAIN YOUR BEAST','A NEW FORM','RAMPAGE','BUILD YOUR COLLECTION']
render_names=['thumb_01_progression','thumb_02_arena_concept','thumb_03_training','thumb_04_rebirth_concept','thumb_05_rampage_concept','thumb_06_collection_concept']
for i,name in enumerate(render_names):
 p=A/'renders'/f'{name}.png'
 if not p.exists():continue
 backdrop=embed(p,1920,1080)
 concept=i!=2
 # Disclosures remain even in no-promotional-text exports to prevent accidental false advertising.
 disclosure=rect(56,1007,600,36,10,INK)+text(76,1032,'CONCEPT ART • NOT LIVE GAMEPLAY' if concept else 'DEVELOPMENT BUILD • TRAINING PROTOTYPE',18)
 if i==1:
  backdrop+=f'<g fill="{GOLD}" stroke="{PAPER}" stroke-width="2">'+group(G['spark'],'translate(840 410) scale(3.2)')+'</g>'
 status='concept only: unimplemented feature/skin' if concept else 'review: implemented prototype; not approved for marketing'
 for mode in ['clean','text']:
  art=backdrop+disclosure
  if mode=='text':
   art+=f'<defs><linearGradient id="fade" x2="0" y2="1"><stop stop-color="{INK}" stop-opacity=".95"/><stop offset="1" stop-color="{INK}" stop-opacity="0"/></linearGradient></defs><rect width="1920" height="310" fill="url(#fade)"/>'+text(66,150,titles[i],100,GOLD if i in [3,4] else PAPER)+text(72,216,'BEAST EVOLUTION  /  ART DIRECTION STUDY',24,TEAL)
  save(name+'__'+mode,art,1920,1080,'thumbnails',status=status,system=name)
for name in ['icon_a_tiny_titan','icon_b_ultimate','icon_c_confrontation','icon_d_evolution']:
 p=A/'renders'/f'{name}.png'
 if p.exists():
  body=embed(p,1024,1024)+f'<rect x="12" y="12" width="1000" height="1000" rx="80" fill="none" stroke="{TEAL if "b_" in name else GOLD}" stroke-width="12"/>'
  save(name,body,1024,1024,'game-icons',status='concept; owner approval required',width=512)

features=[('rampage','RAMPAGE','flame',4),('rebirth','A NEW FORM','rebirth',3),('daily-wheel','DAILY WHEEL','wheel',0),('new-animal','MEET YOUR BEAST','paw',0),('rare-skin','RARE SKIN STUDY','gem',3),('training','TRAIN YOUR BEAST','treadmill',2),('tournament','ARENA TOURNAMENT','trophy',1),('collection','YOUR COLLECTION','book',5),('seasonal','SEASONAL EVENT','gift',5)]
for name,title,glyph,idx in features:
 p=A/'renders'/f'{render_names[idx]}.png'
 imagepart=f'<svg x="570" y="0" width="710" height="400" viewBox="700 150 1220 800">{embed(p,1920,1080)}</svg>' if p.exists() else ''
 bg=rect(0,0,1280,400,28,INK)+imagepart+f'<path d="M0 0 H670 L530 400 H0Z" fill="{INK}"/>'+f'<path d="M0 382 H510 L528 400 H0Z" fill="{TEAL}"/>'
 for mode in ['clean','text']:
  art=bg+f'<g fill="{GOLD}" stroke="{INK}" stroke-width="3">'+group(G[glyph],'translate(44 38) scale(1.3)')+'</g>'
  if mode=='text':art+=text(44,200,title,40 if len(title)>15 else 48)+text(47,250,'BEAST EVOLUTION',22,TEAL)
  art+=text(44,354,'CONCEPT TEMPLATE • EDIT TEXT BEFORE REVIEW',15,'#aec0d4')
  save('banner_'+name+'__'+mode,art,1280,400,'banners',status='template; feature approval required',system=name)

(A/'source-files/raster-jobs.json').write_text(json.dumps(jobs),encoding='utf8')
if '--sheets-only' not in sys.argv:subprocess.run(['node',str(A/'source-files/rasterize.cjs'),str(A/'source-files/raster-jobs.json')],check=True)
for row in manifest:
 p=ROOT/row['export'];row['bytes']=p.stat().st_size
(A/'branding/manifest.json').write_text(json.dumps({'version':1,'created':'2026-12-06','assets':manifest},indent=2),encoding='utf8')
(A/'branding/manifest.csv').write_text('name,purpose,source,export,width,height,approval,roblox_asset_id,tested_in_game\n'+'\n'.join(','.join([r['name'],r['purpose'],r['source'],r['export'],str(r['dimensions'][0]),str(r['dimensions'][1]),r['approval'],'','false']) for r in manifest),encoding='utf8')
# Inspectable contact sheets use neutral backplates, so alpha is visible.
font=ImageFont.truetype('C:/Windows/Fonts/arialbd.ttf',16)
def sheet(name,items,cols,cell,exact=None):
 w,h=cell;out=Image.new('RGB',(cols*w,math.ceil(len(items)/cols)*h),(19,32,49));d=ImageDraw.Draw(out)
 for i,(title,p) in enumerate(items):
  x=i%cols*w;y=i//cols*h;im=Image.open(p).convert('RGBA');im.thumbnail((exact,exact) if exact else (w-24,h-45));out.paste(im,(x+(w-im.width)//2,y+8),im);label=title
  while d.textlength(label,font=font)>w-20:label=label[:-1]
  d.text((x+10,y+h-28),label,font=font,fill='white')
 out.save(A/'branding/contact-sheets'/f'{name}.jpg',quality=92)
sheet('01_ui_icons',[(n,A/'ui-icons'/f'{n}__normal.png') for n,c in icon_entries],7,(180,180))
sheet('02_icon_states',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='ui-icons' and r['system']=='statistics'],8,(140,155))
sheet('03_experience_icons',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='game-icons'],4,(320,350))
sheet('04_thumbnails',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='thumbnails'],2,(640,390))
sheet('05_rarity',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='rarity' and r['name'].endswith(('__badge','__card'))],7,(180,260))
sheet('06_logos',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='branding'],1,(1100,355))
sheet('07_banners',[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='banners' and r['name'].endswith('__text')],2,(640,240))
sheet('08_small_size',[(f'{n} @32',A/'ui-icons'/f'{n}__normal.png') for n,c in icon_entries],9,(100,80),32)
print('ART_PACK',len(manifest),'exports;',len(icon_entries),'unique UI icons')

for px in [50,96,150]:
 sheet('09_game_icons_'+str(px),[(r['name'],ROOT/r['export']) for r in manifest if r['purpose']=='game-icons'],4,(200,200),px)
