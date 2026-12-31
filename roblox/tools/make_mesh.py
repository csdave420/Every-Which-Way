"""The web game's scenery, vehicles and trees -> models/world_*.glb with the colours as one small picture, and an index of
where every mesh belongs. Run after the exports; make_look.py then places them once Studio has given each one an id."""
import json,re,sys,os,io,collections,numpy as np,colorsys; sys.path.insert(0,__file__.rsplit('/',1)[0]); import mesh as me, shapes as sh
from PIL import Image
OUT=os.path.join(os.path.dirname(__file__),'..','models'); os.makedirs(OUT,exist_ok=True)
D=json.load(open('/tmp/scene.json')); X=json.load(open('/tmp/map_parts.json'))['parts']; INK=me.INK
SKIP=re.compile(re.search(r"SKIP=re\.compile\(r'(.*?)'\)",open(os.path.dirname(__file__)+'/make_map.py').read()).group(1))
# ---- colours: each gets a square in a picture, and tops of things have their own so snow can settle on them
KEYS={}; 
def key(col,top=False,kind=''): return KEYS.setdefault((int(col),bool(top),kind),len(KEYS))
def rgb(c): return np.array([c>>16&255,c>>8&255,c&255])/255
SNOW=np.array([.965,.973,1.]); COVER={'':1,'road0':.62,'road1':.36,'road2':.2,'road3':0,'dry':0}
def leaf(c,k,season): # the web game's own sums for each season's leaves; k says which sort of tree
    h=[.12,.3,.37,.55,.85][k]; l=c[1]*1.9
    b=np.array([.9,.42,.58]) if h<.24 else np.array([.95,.84,.87]) if h<.4 else c*np.array([1.05,1.16,.85])
    if h<.4: b=b*(.55+.5*l)
    f=(np.array([.72,.13,.03]) if h<.34 else np.array([.86,.31,.03]) if h<.68 else np.array([.85,.55,.05]))*(.45+.62*l)
    return [b,c,f,np.array([.36,.2,.09]),np.array([.36,.2,.09])][season]
def shade(c,sat=1.05): g=float(np.dot(c,[.3,.59,.11])); return np.clip(g+(c-g)*sat,0,1)
SEASONS=['spring','summer','fall','winter','snow']
def palette(season,n=32,px=32):
    im=np.zeros((n*px,n*px,3),np.uint8)+255
    for (col,top,kind),i in KEYS.items():
        c=rgb(col)
        if kind.startswith('leaf'): c=leaf(c,int(kind[4:]),season)
        if season==4 and top: c=c+(SNOW-c)*COVER.get(kind,1)
        im[i//n*px:i//n*px+px,i%n*px:i%n*px+px]=np.round(shade(c)*255)
    b=io.BytesIO(); Image.fromarray(im).save(b,'PNG'); return b.getvalue()
def uv(i,n=32): return np.array([(i%n+.5)/n,(i//n+.5)/n])
def keys(T,col,kind='',lo=.52):
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); y=n[:,1]/np.maximum(np.linalg.norm(n,axis=1),1e-12); cs=col if isinstance(col,list) else [col]*len(T)
    return [key(c,a>lo,kind) for c,a in zip(cs,y)]
WIN={0x41506f:.28,0x52658a:.7,0xffdf9a:1.,0x6fb4cf:.7}; R=np.random.default_rng(8)
items=[]; glow=[]; BIG=re.compile(r'^(world|store|food|fair|golf|swim|snow|hunt|sport|jobs)')
def put(q,M,src,kind=''):
    T,L,line=me.shape(q,M)
    if not len(T): return
    col=line if isinstance(line,list) else q['col'] if isinstance(q['col'],int) else 0xffffff; c=T.reshape(-1,3).mean(0); K=keys(T,col,kind); parts=[(T,K)]; ink=key(INK,False,'dry')
    if L is not None: parts.append((L,[ink]*len(L)))
    if isinstance(line,tuple) and line[0]=='b' and line[3]:
        s=np.sort(line[2])
        if s[1]>2.4 and s[0]>.5 and BIG.match(src): E=me.edges(line[1],line[2],line[3]); parts.append((E,[ink]*len(E)))
    items.append((c,np.concatenate([a for a,_ in parts]),sum((b for _,b in parts),[])))
    if q['k']=='b' and q['col'] in WIN and not src.startswith('fair') and R.random()<WIN[q['col']] and max(line[2])<4:
        g=(np.array(line[2])/2+.03)/(np.array(line[2])/2); glow.append((c,(me.unit('b')*g)@line[1][:3,:3].T+line[1][:3,3]))
def lift(M,dy): M=M.copy(); M[1,3]+=dy; return M
layer=0
for e in D:
    src=e['src']
    if 'Q' not in e: continue
    M=sh.mat(e['mw']); Ms=[M@sh.mat(e['im'][i*16:i*16+16]) for i in range(e['inst'])] if e['inst'] else [M]
    if src.startswith('world.js:301'):
        for q in e['Q']: put(q,lift(M,.1),src,f'road{layer}')
        layer+=1; continue
    if src.startswith('world.js:552'):
        for q in e['Q']: put(q,lift(M,.1),src,'road1')
        continue
    if not (e['vis'] or src.startswith(('food.js:76','store.js:31','water.js:54','water.js:59'))) or SKIP.match(src): continue
    BED=src.startswith('water.js:59'); kelp=BED and e['inst']==260
    for k_,m in enumerate(Ms):
        for i_,q in enumerate(e['Q']):
            if kelp and (k_%2 or i_%5 in(1,3) or i_//5==3): continue
            if BED and e['inst']==230 and (k_%2 or i_>9): continue
            if BED and not kelp: q=dict(q,col=(0xf2745a,0xf2b53b,0x7c4c7d,0x36a398,0xe2483d)[k_%5])
            put(q,m,src.split('<')[0],'dry' if src.startswith('water') else '')
for p in X: # things the map builder draws itself
    if p['src'] in('pitch','jobs.js:house','jobs.js:buoy'):
        s=np.array(p['z']); Rm=np.array(p['R']); M=np.eye(4); M[:3,3]=p['p']
        if p['s']=='Block': M[:3,:3]=Rm*s; k='b'
        elif p['s']=='Ball': M[:3,:3]=Rm*(s/2); k='s1'
        else: M[:3,:3]=Rm@np.array([[0,1,0],[1,0,0],[0,0,-1.]])*np.array([s[1]/2,s[0],s[2]/2]); k='c24_1' if s[1]>8 else 'c10_1'
        if p['src']=='pitch': M[1,3]+=.0
        put(dict(k=k,col=p['c']),M,p['src'],'road1' if p['src']=='pitch' else '')
print(len(items),'shapes',sum(len(t) for _,t,_ in items),'triangles',len(KEYS),'colours')
# ---- the web game's sky, worked out for each side of the box Roblox draws it on
lin=lambda c:np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4); srgb=lambda c:np.where(c<=.0031308,c*12.92,1.055*np.maximum(c,0)**(1/2.4)-.055); st=lambda a,b,v:(lambda t:t*t*(3-2*t))(np.clip((v-a)/(b-a),0,1))
def heavens(h,dark,warm):
    h=h[...,None]; H,B_,D_,S_=[lin(rgb(c)) for c in(0xfde6c8,0x8fd0ea,0x4aa3dc,0x2b9bb0)]; c=H+(B_-H)*st(0,.16,h); c=c+(D_-c)*st(.12,.6,h)
    if warm: c=c+(lin(rgb(0xf79a6a))-c)*warm*(1-st(.0,.3,h))+(lin(rgb(0x8a78b8))-c)*warm*.55*st(.12,.5,h)*(1-st(.5,1,h))
    c=np.where(h<0,S_+(H-S_)*(1-st(0,.10,-h))*.8,c); n=c*np.array([.10,.115,.24])+np.array([.012,.016,.05]); return np.round(np.clip(srgb(c+(n-c)*dark),0,1)*255).astype(np.uint8)
def skies(n=512):
    out={}; a=(np.arange(n)+.5)/n*2-1; X_,Y_=np.meshgrid(a,-a); L_=np.sqrt(1+X_*X_+Y_*Y_)
    for name,dark,warm in(('day',0,0),('gold',.12,.55),('dusk',.5,.8),('late',.82,.35),('night',1,0)):
        for face,h in(('side',Y_/L_),('up',1/L_),('down',-1/L_)):
            b=io.BytesIO(); Image.fromarray(heavens(h,dark,warm)).save(b,'PNG'); out[f'sky_{name}_{face}']=b.getvalue()
    return out
# ---- cut into pieces small enough for Roblox
MESH=[] # name, triangles, keys, what it is
def curve(x,z,n=64): # order squares so that neighbours in the list are neighbours on the ground
    d=0; s=n//2
    while s: rx=int((x&s)>0); rz=int((z&s)>0); d+=s*s*((3*rx)^rz); (x,z)=((s-1-z if rx else z),(s-1-x if rx else x)) if not rz else (x,z); x&=n-1; z&=n-1; s//=2
    return d
def pack(L,name,step=60,most=19000,wide=600):
    cells=collections.defaultdict(list)
    for q in L: cells[(int((q[0][0]+1920)//step),int((q[0][2]+1920)//step))].append(q)
    now=[];count=0; box=None
    def close():
        if now:
            T=np.concatenate([q[1] for q in now]); K=sum((q[2] for q in now),[]) if len(now[0])>2 else None; MESH.append([f'{name}_{sum(1 for m in MESH if m[3]==name):03d}',T,K,name])
    for k in sorted(cells,key=lambda k:curve(*k)):
        for q in sorted(cells[k],key=lambda q:(q[0][0]//20,q[0][2])):
            P=q[1].reshape(-1,3); lo,hi=P.min(0),P.max(0); nb=(lo,hi) if box is None else (np.minimum(box[0],lo),np.maximum(box[1],hi))
            if now and (count+len(q[1])>most or max(nb[1]-nb[0])>wide): close(); now=[];count=0; nb=(lo,hi)
            now.append(q); count+=len(q[1]); box=nb
    close()
deep=[q for q in items if q[0][1]<1.2 and q[0][2]>900]; top=[q for q in items if not(q[0][1]<1.2 and q[0][2]>900)]
pack(top,'land'); pack(deep,'sea',wide=660); pack(glow,'glow',wide=660)
# ---- trees, once each, and where they all stand
me.SCALE[0]=1.5
def model(name,Q,kind='',M=np.eye(4),lo=.52,ink=True):
    T=[];K=[]
    for q in Q:
        t,l,line=me.shape(q,M); k=keys(t,line if isinstance(line,list) else q['col'],kind,lo); T.append(t); K+=k
        if l is not None and ink: T.append(l); K+=[key(INK,False,'dry')]*len(l)
    MESH.append([name,np.concatenate(T),K,'model'])
Rt=next(e['Q'] for e in D if e['src'].startswith('world.js:518')); Pt=next(e['Q'] for e in D if e['src'].startswith('world.js:519')); wood=[q for q in Rt if q['k'][0]=='c']; tops=[q for q in Rt if q['k'][0]=='s']
model('tree_trunk',wood); [model(f'tree_leaf{k}',tops,f'leaf{k}') for k in range(5)]; model('tree_pine',Pt,'',lo=.3)
Cl=next(e for e in D if e['src'].startswith('world.js:539')); model('cloud',Cl['Q'],'dry',ink=False)
trees=[]
for e in D:
    if e['src'].startswith(('world.js:518','world.js:519')):
        for i in range(e['inst']):
            m=np.array(e['im'][i*16:i*16+16]).reshape(4,4).T; x,y,z=m[:3,3]; h=float(np.modf(np.sin(x*12.9898+z*78.233)*43758.5453)[0]%1); s=np.linalg.norm(m[:3,:3],axis=0); trees.append([1 if '519' in e['src'][:12] else 0,round(float(x),2),round(float(y),2),round(float(z),2),round(float(np.arctan2(m[0,2],m[0,0])),3),round(float(s[0]),3),round(float(s[1]),3),0 if h<.24 else 1 if h<.34 else 2 if h<.4 else 3 if h<.68 else 4])
json.dump(trees,open('/tmp/trees.json','w'))
# ---- vehicles: a mesh for each part that moves, and one for the paint
me.SCALE[0]=.8
V=json.load(open('/tmp/data.json'))['models']; rides={}
def envelope(): # the balloon's striped bag
    pts=[]
    for i in range(17): an=-1.18+(np.pi/2+1.18)*i/16; pts.append((max(.01,np.cos(an)*7.6*((.62+.38*(an+1.18)/1.18) if an<0 else 1)),np.sin(an)*(9.2 if an<0 else 7.4)))
    T=[];C=[]
    for (r0,y0),(r1,y1) in zip(pts,pts[1:]):
        for j in range(24):
            a,b=j/24*2*np.pi,(j+1)/24*2*np.pi; P=lambda r,y,t:[r*np.sin(t),y+13.4,r*np.cos(t)]; q=[P(r0,y0,a),P(r0,y0,b),P(r1,y1,b),P(r1,y1,a)]
            for t in([q[0],q[1],q[2]],[q[0],q[2],q[3]]):
                c=np.mean(t,0); k=int((np.arctan2(c[2],c[0])+np.pi)//(np.pi/6))%2; T.append(t); C.append(0xf2b53b if 0<c[1]-13.4<2.4 else 0xf2745a if k else 0xf8e6c6)
    return np.array(T),C
exec(re.search(r'PAINT=dict\([^)]*\)',open(os.path.dirname(__file__)+'/make_rides.py').read()).group(0))
for name in('bike','bmx','skate','board','sled','car','truck','moto','plane','glider','balloon','chute','boat','sail','sub'):
    m=V[name]; H={k:v for k,v in m['piv'].items() if k not in('disc','flame')}; G=collections.defaultdict(list)
    for p in m['parts']:
        if p['grp']=='flame' or not p['Q']: continue
        for q in p['Q']: G[p['grp'] if p['grp'] in H else ''].append((q,sh.mat(p['m'])))
    for g,L in G.items():
        for paint in(0,1):
            T=[];K=[]
            for q,M in L:
                t,l,line=me.shape(q,M)
                if (q['col']==PAINT[name])==bool(paint) and len(t): T.append(t); K+=keys(t,line if isinstance(line,list) else q['col'],'dry') if not paint else [key(0xffffff,False,'dry')]*len(t)
                if l is not None and not paint: T.append(l); K+=[key(INK,False,'dry')]*len(l)
            if name=='balloon' and not g:
                E,C=envelope(); C=np.array(C); pick=(C==0xf2745a)==bool(paint); T.append(E[pick]); K+=[key(int(c) if not paint else 0xffffff,False,'dry') for c in C[pick]]
                if not paint: L_=me.swell(E,.07)[:,::-1]; T.append(L_); K+=[key(INK,False,'dry')]*len(L_)
            if T: n=f"ride_{name}_{g or 'body'}{'_paint' if paint else ''}"; MESH.append([n,np.concatenate(T),K,'ride']); rides.setdefault(name,[]).append([n,g,paint])
json.dump(rides,open('/tmp/ride_meshes.json','w'))
# ---- plain shapes, for everything the games build as they go: each one as it is, and inside out for its outline
me.U['w']=np.array([[[-.5,-.5,-.5],[.5,-.5,-.5],[.5,-.5,.5]],[[-.5,-.5,-.5],[.5,-.5,.5],[-.5,-.5,.5]],[[-.5,-.5,.5],[.5,-.5,.5],[.5,.5,.5]],[[-.5,-.5,.5],[.5,.5,.5],[-.5,.5,.5]],[[-.5,-.5,-.5],[-.5,.5,.5],[.5,.5,.5]],[[-.5,-.5,-.5],[.5,.5,.5],[.5,-.5,-.5]],[[-.5,-.5,-.5],[-.5,-.5,.5],[-.5,.5,.5]],[[.5,-.5,-.5],[.5,.5,.5],[.5,-.5,.5]]])
UNITS=['b','w','s1','s2','k8','k14','c6_1','c8_1','c12_1','c20_1','c10_0.85','c10_0.7','c10_0.5','c10_0.25']
for u in UNITS:
    T=me.unit(u); u=u.replace('0.',''); MESH.append(['unit_'+u,T,None,'unit']); MESH.append(['ink_'+u,T[:,::-1],None,'unit'])
c=collections.Counter(); t=collections.Counter()
for n,T,K,k in MESH: c[k]+=1; t[k]+=len(T)
print(dict(c),dict(t),'most in one',max(len(m[1]) for m in MESH),len(KEYS),'colours')
assert len(KEYS)<=1024 and max(len(m[1]) for m in MESH)<20000
import pickle; pickle.dump((MESH,KEYS),open('/tmp/meshes.pkl','wb'))
pics={f'colours_{n}':palette(i) for i,n in enumerate(SEASONS)}; pics.update(skies()); b=io.BytesIO(); Image.new('RGB',(64,64),(255,255,255)).save(b,'PNG'); pics['blank']=b.getvalue()
import glob; pics.update({os.path.basename(f)[:-4]:open(f,'rb').read() for f in sorted(glob.glob(os.path.dirname(os.path.abspath(__file__))+'/pictures/*.png'))})
[open(f'{OUT}/{n}.png','wb').write(p) for n,p in pics.items()]
index={}; UV=np.array([uv(i) for i in range(len(KEYS))]); PN=list(pics)
def write(M,path,pn=()): # each picture rides in on one of the meshes
    g=me.Glb([(n,pics[n]) for n in pn],clear=('icons','signs','fx'))
    for i,(n,T,K,k) in enumerate(M):
        U=UV[np.array(K)] if K is not None else np.zeros((len(T),2))+.5; lo,hi=T.reshape(-1,3).min(0),T.reshape(-1,3).max(0)
        index[n]=dict(c=((lo+hi)/2).round(4).tolist(),s=(hi-lo).round(4).tolist(),k=k,n=len(T)); at=(0,0,0) if k in('land','sea','glow') else (-200+(i%20)*14,60,-300-(i//20)*14)
        g.add(n,T,U,i if i<len(pn) else None,at=at,smooth=(1 if n=='unit_s2' else -1 if n=='ink_s2' else False))
    g.save(path); print(path.split('/')[-1],len(g.nodes),'meshes',round(os.path.getsize(path)/1e6,1),'MB')
S_=[m for m in MESH if m[3] in('model','ride','unit')]; W_=[m for m in MESH if m[3] not in('model','ride','unit')]
write(S_,f'{OUT}/1_models.glb',PN)
part=[];size=0;k=2
for m in W_+[None]:
    if m is None or size+len(m[1])>210000: write(part,f'{OUT}/{k}_island.glb'); part=[];size=0;k+=1
    if m: part.append(m); size+=len(m[1])
json.dump(index,open(f'{OUT}/index.json','w')); print(len(MESH),'meshes',len(pics),'pictures; widest',max(max(v['s']) for v in index.values()))
