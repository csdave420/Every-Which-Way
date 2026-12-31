"""Web game data -> JSON modules (Rojo turns each .json into a ModuleScript). Positions stay in metres; the scripts multiply by Config.SCALE."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import json,math,re
D=json.load(open('/tmp/data.json')); I=json.load(open('/tmp/island.json')); SN=json.load(open('/tmp/snow.json')); S=ROOT+'src/shared/Data/'; V=ROOT+'src/server/Data/'
def out(path,o): open(path,'w').write(json.dumps(o,ensure_ascii=False,separators=(',',':'))); print(path.split('/')[-1],len(json.dumps(o)))
def r2(v): return round(v,2)
def thin(P,step): # keep a point about every `step` metres
    o=[P[0]]; d=0
    for a,b in zip(P,P[1:]):
        d+=math.hypot(b[0]-a[0],b[2]-a[2])
        if d>=step: o.append(b); d=0
    if o[-1]!=P[-1]: o.append(P[-1])
    return [[round(q[0],1),round(q[1],1),round(q[2],1)] for q in o]
KEEP=['climb','swim','bike','bmx','skate','quad','inline','ice','sled','ski','board','moto','car','truck','sail','boat','sub','dive','chute','hang','glider','balloon','plane','train','fish','kite','bunch','golf','putt','disc','soccer','hoops','football','baseball','archery','hunt','bungee']
TREES=KEEP[:-1]+['fair','bungee'] # Comet Park is free, so it's a skill but not in any shop
WHAT={'chute':'Without one, a long fall ends badly','dive':'Tank, mask and fins: stay under far longer'}
out(S+'Shop.json',dict(order=KEEP,able={k:dict(name=D['able'][k][0],what=WHAT.get(k,D['able'][k][1]),store=D['able'][k][2],models=[dict(name=m[0],price=m[1]) for m in D['able'][k][3]]) for k in KEEP},
  stores={k:dict(name=s['name'],what=s['what'],x=s['x'],z=s['z'],yaw=s['yaw'],items=[i for i in KEEP if D['able'][i][2]==k]) for k,s in D['store'].items()}))
# skill trees: only skills that do something in this version
TXT={('swim','breast'):'Swim 30% faster.',('swim','crawl'):'Another 25% faster at the surface.',('swim','fly'):'Sprint works in the water too.',('swim','under'):['Deep breath','Hold your breath half as long again.'],('swim','lungs'):'Hold your breath 60% longer.',('swim','dolphin'):'Swim 50% faster underwater.',('swim','sta1'):'50 more stamina, in and out of the water.',('swim','float'):'Get your breath back twice as fast at the surface.',('swim','sta2'):'Another 50 stamina.',
 ('dive','kick'):['Kick','Sprint underwater for a burst of speed.'],('dive','torch'):'A bright lamp when you dive.',('dive','deep'):'Your depth limit goes from 22 m to 50 m.',('dive','sense'):'Nearby treasure shows on your screen.',('boat','finder'):'Nearby treasure shows on your screen.',('sub','sonar'):'Treasure shows from twice as far.',('sub','lamp'):'Brighter lamps for the deep.',('sub','claw'):'Pick up treasure from twice as far.',
 ('truck','trail'):'The trailer follows closer and swings less.',('chute','eye'):'Landing targets count from further out.',('balloon','chart'):'See which way the wind blows higher up.'}
DROP=set() # nothing is left out
T={}
for k in TREES:
    t=D['trees'][k]; cols=[]
    for title,L in t['cols']:
        prev=None; c=[]
        for n in L:
            if (k,n[0]) in DROP: continue
            x=TXT.get((k,n[0])); name=x[0] if isinstance(x,list) else n[1]; text=x[1] if isinstance(x,list) else x or n[2]; c.append(dict(id=n[0],name=name,text=text,up=n[3] if len(n)>3 else prev)); prev=n[0]
        cols.append(dict(title=title,skills=c))
    T[k]=dict(name=t['name'],use=t['use'],cols=cols)
out(S+'Trees.json',dict(order=TREES,trees=T,need=[120,300,560,920,1400,2020,2800,3760,4920,6300,7900,9700]))
out(S+'Rides.json',dict(gear=D['gear'],drive=D['spec'],fly=D['fly'],water=dict(boat=dict(name='Motorboat',max=20,acc=5.2,draft=.8,cam=[10,3.6]),sail=dict(name='Sailboat',draft=1.5,cam=[15,6.4]),sub=dict(name='Submarine',max=17,acc=5.6,draft=2.2,cam=[14,4.4])),
  tiers=dict(gear=[dict(max=.82,acc=.8,push=.85,turn=.92,brake=.85,jump=.93),{},dict(max=1.17,acc=1.25,push=1.22,turn=1.12,brake=1.18,jump=1.1)],drive=[dict(max=.8,acc=.78,lat=.9,brk=.86),{},dict(max=1.22,acc=1.3,lat=1.15,brk=1.2)],water=[dict(max=.8,acc=.8),{},dict(max=1.3,acc=1.35)],plane=[dict(T=.94,D=1.06),{},dict(T=1.22,D=.84,Vs=.95)],glider=[dict(D=1.12),{},dict(D=.78,Vs=.94)])))
out(S+'Tricks.json',D['tricks'])
out(S+'Food.json',dict(food={k:dict(name=f[0],price=f[1],health=f[2],pep=f[3],fat=f[4]) for k,f in D['food'].items()},menus={k:dict(name=m['name'],menu=m['menu']) for k,m in D['kind'].items()},stands=[dict(id=s['id'],kind=s['kind'],x=s['x'],z=s['z'],y=s['y'],fx=s['fx'],fz=s['fz']) for s in D['stands']],
  aid=[[r2(s['x']),r2(s['y']),r2(s['z'])] for s in I['spots'] if s['label']=='First aid']))
Q={}
for k in [k for k in ('car','moto','truck','train','plane','boat','dive','sub','fish','hunt','bungee') if k in D['bank']]: Q[k]={lv:[dict(q=q[0],sign=q[1],a=q[2],why=q[3]) for q in L] for lv,L in D['bank'][k].items()}
out(V+'Questions.json',dict(bank=Q,paper=D['paper']))
P=I['places']; Y=P['YARD']; slope=D['slopes']
def path(P,step): return thin(P,step)
def level(L): return [[r2(q[0]),r2(q[1]),r2(q[2]),r2(q[3])] for q in L]
out(S+'Courses.json',dict(
  clock={k:dict(name=c['name'],how=c['how'],need=c.get('need'),text=c['text'],gates=[[r2(g[0]),r2(g[1]),r2(g[2]),g[3]] for g in c['L']],start=[r2(v) for v in c['start']],medals=m) for k,c,m in ((k,D['courses'][k],dict(dash=[[38,30],[46,18],[58,10]],town=[[78,45],[95,28],[120,15]],ring=[[72,70],[90,42],[115,22]],ski=[[24,40],[31,25],[42,12]])[k]) for k in ('dash','town','ring','ski'))},
  slalom=dict(gates=SN['gates'],start=SN['start'],poles=SN['poles']),
  street=[dict(name=l['name'],boss=l['boss'],text=l['text'],pay=l['pay'],gap=l['gap'],laps=l['laps'],P=path(l['P'],12)) for l in I['ladder']],
  slope={k:dict(name=slope[k]['name'],text=slope[k]['text'],P=path(slope[k]['P'],8),pads=level(slope[k]['pads']),orbs=level(slope[k]['orbs']),rings=[[r2(x) for x in q] for q in slope[k]['rings']],speeds=slope[k].get('cups') or [20,24,28.5],marks=slope[k].get('marks')) for k in ('thunder','blue','park')},
  drift=[dict(id=e['id'],name=e['name'],text=e['text'],laps=e.get('laps',1),w=e['w'],marks=e['marks'],P=path(e['P'],8)) for e in I['drift']],
  parks={k:dict(name=p['name'],gear=p['gear'],start=[r2(v) for v in p['start']],marks=p['marks'],combo=p['combo'],grind=p['grind'],word=p['word'],crates=p['crates'],wheel=p['wheel'],cash=p['cash'],gaps=[dict(name=g[0],a=g[1],ra=g[2],b=g[3],rb=g[4],pts=g[5],tall=g[6] if len(g)>6 else None) for g in p['gaps']]) for k,p in D['parks'].items()}))
STOPS=[[-82.5,-30,'Mill Street'],[-30,-82.5,'North Row'],[30,-77.5,'Mint Lane'],[77.5,30,'the skate park'],[-2.5,52,'the Licence Centre'],[-120,82.5,'South Walk'],[120,-82.5,'East Side'],[-77.5,-120,'Old Town'],[82.5,120,'Yard Corner'],[2.5,-120,'North Gate']]
ring=next(r for r in I['roads'] if r['name']=='ring')['P']
def on(x,z,n):
    k=min(range(len(ring)),key=lambda i:(ring[i][0]-x)**2+(ring[i][2]-z)**2); a,b=ring[k],ring[(k+1)%len(ring)]; d=math.hypot(b[0]-a[0],b[2]-a[2]); tx,tz=(b[0]-a[0])/d,(b[2]-a[2])/d; return [r2(a[0]-tz*2.6),r2(a[2]+tx*2.6),n]
FAR=[on(310,960,'the Harbour'),[-815,77.5,'the Airfield'],[757,-612,'Frozen Lake'],[994,332,'Balloon Meadow'],on(-60,965,'the Promenade'),[157.5,205,'Town Central']]
DOORS=[]
for bi,bj,n in ((0,0,'Mill Street'),(1,0,'North Row'),(2,0,'Mint Lane'),(3,0,'East Side'),(0,1,'Market Row'),(3,1,'Coin Street'),(0,2,'West Side'),(3,2,'Yard Road'),(0,3,'South Walk'),(1,3,'Station Street'),(2,3,'Rail View')):
    for s in (-1,1): DOORS.append([-120+bi*80+s*31.5,-120+bj*80+12*s,f"{3+(bi*7+bj*5+s)%28} {n}"])
sp=lambda l:[ [r2(s['x']),r2(s['y']),r2(s['z'])] for s in I['spots'] if s['label']==l]
# the rest of the web game's travel list. `gear`: what you're put on when you arrive, if you own one of them
MORE=[dict(id=i,name=n,x=x,z=z,yaw=y,icon=k,small=True,**e) for i,n,x,z,y,k,e in (
  ('skate','Skate park',33,62,math.pi,'skate',dict(gear=['skate'])),('roof','Skyline roof',-40,-42,0,'chute',dict(y=134,need='chute')),
  ('train','Town Central',26,241,math.pi,'train',dict(y=9)),('tests','Test yard',195,78,1.57,'car',{}),
  ('thunder','Thunder Run',257.8,-986.3,0,'snow',dict(gear=['board','ski','sled'])),('skitop','Ski Hill top',-635,-1004.8,.18,'snow',dict(gear=['ski','board','sled'])),
  ('dock','Swimming dock',-4.4,1112,0,'swim',dict(y=2.9)),('gorge','Gorge bungee',-405,600.4,0,'bungee',dict(y=45)),('crane','Crane bungee',292,1194.5,-1.57,'bungee',dict(y=3.7)),
  ('hunt','Hunting lodge',-179,508,1.57,'hunt',{}),('putt','Mini putt',232,472,math.pi,'flag',{}))]
out(S+'Places.json',dict(stops=STOPS,far=FAR,doors=DOORS,pots=[[360,1250],[250,1300],[470,1260],[180,1240],[420,1330],[120,1320],[540,1300]],crates=[[90,1190],[205,1192],[250,1215],[400,1185],[440,1190],[35,1200],[345,1210]],
  scans=[[320,-10,1290],[230,-16,1350],[400,-20,1390],[180,-24,1420],[480,-14,1330],[330,-30,1440]],loot=D['loot'],targets=P['targets'],thermals=P['thermals'],tower=dict(x=P['TOWER']['x'],z=P['TOWER']['z'],top=P['TOWER']['top']),
  tests=sp('Licence tests'),liftUp=[-599,-627],rails=[[r2(v) for v in R[:6]] for R in I['rails']],ramps=[{k:r2(float(r[k])) if k not in('c','s') else round(float(r[k]),5) for k in ('x','z','hx','hz','c','s','y0','y1','pow') if r.get(k) is not None} for r in json.load(open('/tmp/ramps.json'))],
  strip=P['STRIP'],pier=dict(x=300,z0=1064,z1=1200,y=3.7),lake=P['LAKE'],ski=P['SKI'],mt=P['MT'],
  roads=[dict(name=r['name'],w=r['w'],closed=r['closed'],P=[[q[0],q[2]] for q in thin([[p[0],p[1],p[2]] for p in r['P']],18)]) for r in I['roads'] if r['name']!='field'],
  rail=[[q[0],q[2]] for q in thin([[p[0],p[1],p[2]] for p in I['rail']['P']],24)],
  map=[dict(id=i,name=n,x=x,z=z+(7 if i=='golf' else 0),yaw=y,icon=k,**({'gear':dict(yard=['skate','bmx'],lake=['ice'],dirt=['bmx'])[i]} if i in('yard','lake','dirt') else {})) for i,n,x,z,y,k in (('town','Town',-40,69,math.pi,'home'),('yard','The Yard',14,-176,2.3,'skate'),('ski','Ski Hill',-575,-614,2.8,'snow'),('mountain','Mountain top',246,-1002,0,'peak'),('lake','Frozen Lake',752,-618,3.1,'snow'),('air','Airfield',-878,284,3.1,'plane'),('meadow','Balloon Meadow',900,346,1.6,'balloon'),('harbour','Harbour',302,1048,0,'boat'),('beach','Beach',-55,1030,0,'sun'),('fair','Comet Park',846,113,1.57,'star'),('sports','Sports park',-176,-86,-1.57,'ball'),('dirt','Dirt jumps',-128,296,1.57,'bike'),('golf','Golf club',240,532,0,'flag'))]+MORE))
