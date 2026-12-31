"""The recorded island -> a list of parts for the map."""
import json,re,sys,numpy as np,collections; sys.path.insert(0,__file__.rsplit('/',1)[0]); import shapes as sh
D=json.load(open('/tmp/scene.json')); I=json.load(open('/tmp/island.json')); g=np.load('/tmp/ground.npz'); H,X0,V=g['H'],float(g['X0']),float(g['V'])
def ground(x,z): i=int((x-X0)/V); j=int((z-X0)/V); return float(H[min(max(j,0),H.shape[0]-1),min(max(i,0),H.shape[1]-1)])
SKIP=re.compile(r'^(models\.js|world\.js:(301|518|519|539|552)|water\.js:(5[0-35-8]|6[0-9]|7[0-9]|2[0-9]|3[0-9])|drift\.js:4|hunt\.js:(66|105|[6-9][0-9])|archery\.js:(19|37|76|147|64)|sky\.js|tests\.js|runs\.js|slope\.js:3[2-9]|jobs\.js|food\.js:53|snow\.js:(82|72|56)|golf\.js:(161|164|18[0-9]|235)|disc\.js:2|crew\.js|midway\.js|soccer|baseball|gridiron|hoops|fair\.js:(77|78|88|97|114|5[5-9])|sport\.js:(47|63)|bungee\.js:(55|163|165)|golf\.js:232|hunt\.js:107|world\.js:427)')
SOC=(32,21); FB=(36.58,18.5,27.43,.9144); HP=(14,7.5)
o=sh.Out(); src=collections.Counter(); signs=[]
for e in D:
    FAR=('COFFEE','BURGERS','ICE CREAM','FISH AND CHIPS','HOT DRINKS','HOT DOGS','TACOS','FIRST AID','ALPINE SUPPLY','HARBOUR MARINE','FLIGHT SHOP')
    if 'sign' in e and (e['vis'] or e['sign']['text'] in FAR): m=sh.mat(e['mw']); p,R,s=sh.split(m); signs.append(dict(p=p.tolist(),R=R.tolist(),w=e['sign']['w'],h=e['sign']['h'],t=e['sign']['text'],sub=e['sign']['sub'],bg=e['sign']['bg'],fg=e['sign']['fg'])); continue
    if 'Q' not in e or not (e['vis'] or e['src'].startswith(('food.js:76','store.js:31','water.js:54','water.js:59'))) or SKIP.match(e['src']): continue
    M=sh.mat(e['mw']); n0=len(o); Ms=[M@sh.mat(e['im'][i*16:i*16+16]) for i in range(e['inst'])] if e['inst'] else [M]
    SEA_BED=e['src'].startswith('water.js:59'); kelp=SEA_BED and e['inst']==260
    for k_,m in enumerate(Ms):
        for i_,q in enumerate(e['Q']):
            if kelp and (k_%2 or i_%5 in(1,3) or i_//5==3): continue # fewer, longer strands
            if SEA_BED and e['inst']==230 and (k_%2 or i_>9): continue
            if SEA_BED and not kelp: q=dict(q,col=(0xf2745a,0xf2b53b,0x7c4c7d,0x36a398,0xe2483d)[k_%5])
            sh.convert(o,q,m,src=e['src'].split('<')[0])
    src[e['src']]+=len(o)-n0

E3=np.eye(3)
def yawR(a): c,s_=np.cos(a),np.sin(a); return np.array([[c,0,s_],[0,1,0],[-s_,0,c]])
# trees
rng=np.random.default_rng(3); n0=len(o)
for x,y,z,k,s_ in I['trees']:
    y=ground(x,z); a=rng.random()*6.28; dx,dz=np.cos(a),np.sin(a)
    if k==1:
        o.cyl((x,y+.7*s_,z),E3,.24*s_,2*s_,0xa8703f,src='trunk')
        for h,r,t,c in ((2.0,1.95,1.5,0x3b7d5c),(3.5,1.45,1.5,0x3b7d5c),(5.0,.95,1.5,0x4a9068),(6.3,.45,1.1,0x5c9e4a)): o.cyl((x,y+h*s_,z),E3,r*s_,t*s_,c,src='pine')
    else:
        o.cyl((x,y+1.4*s_,z),E3,.24*s_,3.2*s_,0xa8703f,src='trunk'); o.put('Ball',(x,y+4.2*s_,z),E3,[4.1*s_]*3,0x86b944,src='leaf'); o.put('Ball',(x+dx*1.1*s_,y+3.5*s_,z+dz*1.1*s_),E3,[2.9*s_]*3,0x5c9e4a,src='leaf')
src['trees']=len(o)-n0; n0=len(o)
def strip(ax,az,bx,bz,w,c,lift=.1,t=.12,ya=None,yb=None,tag='line'): # a flat painted strip that follows the ground
    ya=ground(ax,az) if ya is None else ya; yb=ground(bx,bz) if yb is None else yb; a=np.array([ax,ya+lift,az]); b=np.array([bx,yb+lift,bz]); d=b-a; L=np.linalg.norm(d)
    if L<.05: return
    Z=d/L; X=np.cross([0,1,0],Z); X/=np.linalg.norm(X); Y=np.cross(Z,X); o.put('Block',(a+b)/2,np.stack([X,Y,Z],1),(w,t,L),c,src=tag)
R=[r for r in I['roads'] if r['name']!='field']
def near_other(x,z,me):
    return any(q is not me and min((p[0]-x)**2+(p[2]-z)**2 for p in q['P'])<(q['w']/2+4)**2 for q in R)
for r in R:
    P=r['P']; acc=0; L=[0]
    for a,b in zip(P,P[1:]): L.append(L[-1]+np.hypot(b[0]-a[0],b[2]-a[2]))
    def at(s_):
        k=int(np.searchsorted(L,s_)); k=min(max(k,1),len(P)-1); t=(s_-L[k-1])/max(1e-6,L[k]-L[k-1]); a,b=P[k-1],P[k]; return a[0]+(b[0]-a[0])*t,a[2]+(b[2]-a[2])*t,(a[4]+(b[4]-a[4])*t) if a[3] and b[3] and a[4] is not None else None
    s_=6
    while s_<L[-1]-6:
        a,b=at(s_),at(s_+4)
        if not near_other(a[0],a[1],r): strip(a[0],a[1],b[0],b[1],.26,0xfff3d2,ya=a[2],yb=b[2])
        s_+=13
src['road lines']=len(o)-n0; n0=len(o)
P=I['rail']['P']; k=2
for i in range(0,len(P),k):
    a,b=P[i],P[(i+k)%len(P)]; d=np.array([b[0]-a[0],b[2]-a[2]]); L_=np.linalg.norm(d)
    if L_>60 or L_<.1: continue
    d/=L_; ya,yb=(a[4] if a[3] and a[4] is not None else None),(b[4] if b[3] and b[4] is not None else None)
    for e in (-.74,.74): strip(a[0]+d[1]*e,a[2]-d[0]*e,b[0]+d[1]*e,b[2]-d[0]*e,.16,0xe9e6ee,.12,.22,ya,yb,'rail')
    for q in (.25,.75): m=np.array([a[0]+(b[0]-a[0])*q,a[2]+(b[2]-a[2])*q]); strip(m[0]-d[1]*1.4,m[1]+d[0]*1.4,m[0]+d[1]*1.4,m[1]-d[0]*1.4,.6,0x6b4c43,.05,.14,ya,yb,'rail')
src['railway']=len(o)-n0; n0=len(o)
for z in range(-290,290,30): strip(-900,z,-900,z+15,1,0xfff3d2)
for e in (-326,306):
    for i in range(8): strip(-913+i*3.7,e,-913+i*3.7,e+20,2,0xfff3d2)
# sports pitches
F=8; W_=0xfffaf0
def slab(cx,cz,w,h,c,y=.06): o.put('Block',(cx,F+y-.1,cz),E3,(w,.2,h),c,src='pitch')
def ln(cx,cz,x0,z0,x1,z1,w=.14,y=.13):
    if abs(x1-x0)>abs(z1-z0): o.put('Block',(cx+(x0+x1)/2,F+y-.05,cz+z0),E3,(abs(x1-x0)+w,.1,w),W_,src='pitch')
    else: o.put('Block',(cx+x0,F+y-.05,cz+(z0+z1)/2),E3,(w,.1,abs(z1-z0)+w),W_,src='pitch')
def box(cx,cz,x0,z0,x1,z1,**k): ln(cx,cz,x0,z0,x1,z0,**k); ln(cx,cz,x0,z1,x1,z1,**k); ln(cx,cz,x0,z0,x0,z1,**k); ln(cx,cz,x1,z0,x1,z1,**k)
PK=I['places']['PARK']
cx,cz=PK['soccer']; [slab(cx-33+i*6,cz,6,49,0x58b35c if i%2 else 0x4da652) for i in range(12)]; box(cx,cz,-SOC[0],-SOC[1],SOC[0],SOC[1]); ln(cx,cz,0,-SOC[1],0,SOC[1]); [box(cx,cz,s_*SOC[0],-9,s_*(SOC[0]-10),9) for s_ in(-1,1)]
cx,cz=PK['field']; slab(cx,cz,FB[0]*2+6,FB[1]*2+6,0x4da652); [slab(cx+s_*(FB[0]+FB[2])/2,cz,FB[0]-FB[2],FB[1]*2,c,.08) for s_,c in((1,0xe0664c),(-1,0x2f6fc4))]; box(cx,cz,-FB[0],-FB[1],FB[0],FB[1]); [ln(cx,cz,y*FB[3],-FB[1],y*FB[3],FB[1]) for y in range(-30,31,5)]
cx,cz=PK['hoops']; slab(cx,cz,32,19,0x4b86c9); slab(cx,cz,HP[0]*2,HP[1]*2,0xd98246,.08); box(cx,cz,-HP[0],-HP[1],HP[0],HP[1],w=.08); ln(cx,cz,0,-HP[1],0,HP[1],w=.08); [box(cx,cz,s_*HP[0],-2.45,s_*(HP[0]-5.8),2.45,w=.08) for s_ in(-1,1)]
cx,cz=PK['ball']; o.put('Cylinder',(cx+18,F-.02,cz),sh.CY,(.2,48,48),0xc98f5a,src='pitch'); o.put('Block',(cx+19.4,F+.02,cz),yawR(np.pi/4),(22,.2,22),0x5bb55f,src='pitch')
for a in(-np.pi/4,np.pi/4): o.put('Block',(cx+np.cos(a)*32,F+.05,cz+np.sin(a)*32),yawR(-a),(64,.12,.14),W_,src='pitch')
src['pitches']=len(o)-n0
# the two houses you can buy
n0=len(o)
for hx,hz,yaw,wall,roof in ((-212,1040,0,0x36a398,0xf8e6c6),(640,-640,1.2,0xa8703f,0xf6f8ff)):
    B=yawR(yaw); hy=ground(hx,hz)
    def at(x,y,z): v=B@np.array([x,y,z]); return (hx+v[0],hy+v[1],hz+v[2])
    def blk(c,x,y,z,w,h,d,Rx=0): cx,sx=np.cos(Rx),np.sin(Rx); o.put('Block',at(x,y,z),B@np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]]),(w,h,d),c,src='jobs.js:house')
    blk(wall,0,1.5,0,7,4,6); blk(wall,0,4.05,0,7,1.1,3.2); blk(roof,0,4.8,1.9,8,.28,4.75,np.arctan2(2.6,3.8)); blk(roof,0,4.8,-1.9,8,.28,4.75,-np.arctan2(2.6,3.8))
    blk(0x3a3350,.8,1,3.05,1.2,2.3,.12); blk(0x6fb4cf,-1.8,1.7,3.05,1.6,1.3,.12); blk(0xa8703f,0,-.1,4,7,.3,2.2); blk(0xfffaf0,2.2,4.9,-1,.9,3,.9)
# crab pot buoys
for x,z in ((360,1250),(250,1300),(470,1260),(180,1240),(420,1330),(120,1320),(540,1300)):
    o.put('Ball',(x,2.2,z),E3,[1.2]*3,0xe2483d,src='jobs.js:buoy'); o.cyl((x,2.2,z),E3,.63,.24,0xfffaf0,src='jobs.js:buoy'); o.cyl((x,3.3,z),E3,.05,1.4,0x3a3350,src='jobs.js:buoy'); o.put('Block',(x+.28,3.8,z),E3,(.55,.36,.05),0xf2b53b,src='jobs.js:buoy')
src['houses and buoys']=len(o)-n0
print(len(o),'parts',src.most_common(40)); print(len(signs),'signs')
json.dump(dict(parts=o,signs=signs),open('/tmp/map_parts.json','w'))
