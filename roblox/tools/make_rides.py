"""Vehicle and gear shapes -> map/Rides.rbxmx: each a Model of light parts welded to an invisible Base at ground level, facing -Z. Things that turn hang on a Motor6D."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import json,sys,numpy as np; sys.path.insert(0,__file__.rsplit('/',1)[0]); import rbx,shapes as sh
D=json.load(open('/tmp/data.json'))['models']; w=rbx.W(); F=np.diag([-1.,1,-1]); PAINT=dict(bike=0x36a398,bmx=0xf2745a,skate=0xf2745a,board=0x36a398,sled=0xe2483d,car=0xf2745a,truck=0x3f7fd0,moto=0xf2b53b,plane=0xf2745a,glider=0xf2b53b,balloon=0xf2745a,chute=0xf2745a,boat=0xf2745a,sail=0x3f7fd0,sub=0xf2745a)
I3=np.eye(3); PAL=dict(coral=0xf2745a,cream=0xf8e6c6,mustard=0xf2b53b,dark=0x3a3350,ink=0x2a1e3d,steel=0xb9b6c4,white=0xfffaf0,teal=0x36a398,plum=0x7c4c7d,red=0xe2483d,wood=0xa8703f,blue=0x3f7fd0)
INK=0x2a1e3d; from make_figure import nat; MESH=json.load(open('/tmp/ride_meshes.json'))
def pieces(refs,ref,gp,gR,L,add): # plain shapes with an ink line round each
    for q in L:
        z=np.array(q['z']); P,R=np.array(q['p']),np.array(q['R'])
        if q['s']=='Cylinder': k='c12_1'; R=R@np.array([[0,1,0],[1,0,0],[0,0,-1.]]); z=np.array([z[1]/2,z[0],z[2]/2])*nat(k)
        elif q['s']=='Wedge': k='w'
        elif q['s'] in('Ball','Egg'): k='s2'
        else: k='b'
        nm='Flame' if q.get('n')=='Flame' else 'Paint' if q.get('n')==1 or q['c']==q.get('paint',-1) else 'Part'
        if nm=='Flame': add(ref,gp,gR,'Flame',rbx.part(F@P*3,F@R,z*3,q['c'],'Wedge','Neon',anchored=False,solid=False,massless=True,alpha=1,shadow=False),'mesh','unit_'+k,F@P*3,F@R,z*3,q['c'],dict(mat='Neon',alpha=1)); continue
        add(ref,gp,gR,nm,None,'mesh','unit_'+k,F@P*3,F@R,z*3,q['c'],{}); t=rbx.thick(np.sort(z),.8)
        if t: add(ref,gp,gR,'Ink',None,'mesh','ink_'+k,F@P*3,F@R,(z+2*t)*3,INK,dict(shadow=False))
def add(ref,gp,gR,nm,_,kind,file,p,R,z,col,o):
    R=R if file[:4] in('unit','ink_') else R; r=w.open('MeshPart',nm,rbx.mesh(file,p,R@rbx.TURN if file[:4] in('unit','ink_') and file[-2:]!='_w' else R,z,col,anchored=False,massless=True,**o)); R2=(R@rbx.TURN if file[:4] in('unit','ink_') and file[-2:]!='_w' else R)@rbx.TURN
    w.one('Weld','Weld',f'<Ref name="Part0">{ref}</Ref><Ref name="Part1">{r}</Ref>'+rbx.cf('C0',gR.T@(p-gp),gR.T@R2)+rbx.cf('C1',(0,0,0),I3)); w.close()
def ride(name,groups,hinges,paint,extra=''):
    m=w.open('Model',name,extra); refs={'':w.one('Part','Base',rbx.part((0,0,0),I3,(1,.2,1),0,anchored=False,solid=False,massless=True,alpha=1,shadow=False))}; pos={'':(np.zeros(3),I3)}; n=0
    for h in sorted(hinges,key=lambda k:k in('front',)): # hinge parts, fork before the wheel it carries
        M=sh.mat(hinges[h]); p,R,_=sh.split(M); p=F@p*3; R=F@R@F; par='fork' if h=='front' and 'fork' in hinges else ''; pp,pR=pos[par]
        refs[h]=w.open('Part','Hinge_'+h,rbx.part(p,R,(.2,.2,.2),0,anchored=False,solid=False,massless=True,alpha=1,shadow=False)); w.one('Motor6D',h,f'<Ref name="Part0">{refs[par]}</Ref><Ref name="Part1">{refs[h]}</Ref>'+rbx.cf('C0',pR.T@(p-pp),pR.T@R)+rbx.cf('C1',(0,0,0),I3)); w.close(); pos[h]=(p,R)
    for file,g,pt in MESH.get(name,[]): # the web game's own model, a mesh for each part that moves
        q=rbx.IX[file]; add(refs[g],*pos[g],'Paint' if pt else 'Body',None,'mesh',file,F@np.array(q['c'])*3,F,np.array(q['s'])*3,paint if pt else 0xffffff,{} if pt else dict(pic='colours_spring')); n+=1
    for g,L in groups.items():
        L=[dict(q,paint=paint) for q in L if name not in MESH or q.get('n')=='Flame']; pieces(refs,refs[g],*pos[g],L,add); n+=len(L)
    w.b.append(''); w.close(); i=w.b.index(next(b for b in w.b if f'referent="{m}"' in b)); w.b[i]=w.b[i].replace('</Properties>',f'<Ref name="PrimaryPart">{refs[""]}</Ref></Properties>'); print(name,n,list(hinges)); return groups
ALL={}
w.open('Folder','Rides')
for name in ('bike','bmx','skate','board','sled','car','truck','moto','plane','glider','balloon','chute','boat','sail','sub'):
    m=D[name]; G={}; H={k:v for k,v in m['piv'].items() if k not in('disc','flame')}
    for p in m['parts']:
        g=p['grp'] if p['grp'] in H else ''; o=G.setdefault(g,sh.Out())
        if not p['Q']: continue
        n0=len(o)
        for q in p['Q']: sh.convert(o,q,sh.mat(p['m']))
        if p['grp']=='flame':
            for q in o[n0:]: q['n']='Flame'; q['a']=1; q['m']='Neon'
    if name=='balloon': # the envelope: a stack of discs, striped
        o=G['']; prof=lambda t:(max(.3,np.cos(t)*7.6*((.62+.38*(t+1.18)/1.18) if t<0 else 1)),np.sin(t)*(9.2 if t<0 else 7.4)); T=np.linspace(-1.18,1.45,14)
        for i in range(13):
            (r0,y0),(r1,y1)=prof(T[i]),prof(T[i+1]); o.cyl(np.array([0,13.4+(y0+y1)/2,0]),I3,(r0+r1)/2,y1-y0+.02,[PAL['coral'],PAL['cream'],PAL['mustard']][[0,1,0,1,0,1,2,2,0,1,0,1,0][i]])
    if name=='sail': # the sails hang on a hinge so they swing with the wind
        pass
    ALL[name]=ride(name,G,H,PAINT[name])
PLUM,CORAL,TEAL,MUST,RED,DARK,WHITE,CREAM,BLUE,STEEL=0x7c4c7d,0xf2745a,0x36a398,0xf2b53b,0xe2483d,0x3a3350,0xfffaf0,0xf8e6c6,0x3f7fd0,0xb9b6c4
X9=np.array([[0,-1,0],[1,0,0],[0,0,1.]])
def feet(name,build): # one Base for each foot, at the ankle
    f=w.open('Model',name,'')
    for side in('L','R'):
        o=sh.Out(); build(o); b=w.one('Part','Base'+side,rbx.part((-.6 if side=='L' else .6,0,0),I3,(.2,.2,.2),0,anchored=False,solid=False,massless=True,alpha=1,shadow=False)); off=np.array([-.6 if side=='L' else .6,0,0])
        pieces(None,b,off*0,I3,o,lambda ref,gp,gR,nm,x,kind,file,p,R,z,col,k,off=off:add(ref,off,gR,nm,x,kind,file,p+off,R,z,col,k))
    w.close(); print(name,'feet')
E3=I3; box=lambda o,c,x,y,z,a,b,d,n=None,R=I3:o.put('Block',(x,y,z),R,(a,b,d),c,**({'n':n} if n else {})); wheel=lambda o,c,x,y,z,r,h:o.cyl((x,y,z),X9,r,h,c)
def quad(o): box(o,CORAL,0,0,.04,.15,.16,.3,1); box(o,DARK,0,-.09,.05,.1,.03,.3); [wheel(o,MUST,x,-.13,z,.045,.05) for x in(-.06,.06) for z in(-.05,.15)]
def inline(o): box(o,TEAL,0,.02,.02,.15,.22,.28,1); box(o,WHITE,0,-.09,.05,.04,.06,.34); [wheel(o,INK,0,-.13,-.08+i*.088,.042,.035) for i in range(4)]
def boot(o,c): box(o,c,0,.03,.03,.15,.24,.29); box(o,WHITE,0,.02,.17,.1,.05,.03)
def ski(o): boot(o,PLUM); box(o,RED,0,-.1,.12,.1,.03,1.62,1); box(o,CREAM,0,-.083,.12,.05,.012,1.4); a=-.42; box(o,RED,0,-.055,1.01,.1,.025,.24,1,np.array([[1,0,0],[0,np.cos(a),-np.sin(a)],[0,np.sin(a),np.cos(a)]]))
def ice(o): box(o,WHITE,0,.03,.02,.15,.24,.28); box(o,BLUE,0,-.03,.02,.155,.04,.285,1); box(o,STEEL,0,-.12,.05,.018,.09,.36)
for n_,b_ in(('quad',quad),('inline',inline),('ice',ice),('ski',ski)): feet(n_,b_)
# hang glider wing (the pilot hangs below its keel), a diving tank
o=sh.Out(); n0,l,r,t,h=[np.array(v) for v in((0,1.55,2.1),(4.9,1.75,-1.1),(-4.9,1.75,-1.1),(0,1.5,-1.5),(0,1.5,.2))]
for a,b,c,col in((n0,l,t,PAL['coral']),(n0,r,t,PAL['mustard'])): o.tri(a,b,c,.05,col)
def rod(o,a,b,rad,col):
    a,b=np.array(a,float),np.array(b,float); d=b-a; L=np.linalg.norm(d); Y=d/L; X=np.cross(Y,[0,0,1.] if abs(Y[2])<.9 else [1.,0,0]); X/=np.linalg.norm(X); o.put('Block',(a+b)/2,np.stack([X,Y,np.cross(X,Y)],1),(rad*2,L,rad*2),col)
for a,b in((n0,l),(n0,r),(n0,t),(l*.55+n0*.45,r*.55+n0*.45)): rod(o,a,b,.035,PAL['steel'])
rod(o,(0,1.5,.35),(.65,.35,.75),.03,PAL['dark']); rod(o,(0,1.5,.35),(-.65,.35,.75),.03,PAL['dark']); rod(o,(.68,.35,.75),(-.68,.35,.75),.035,PAL['dark']); ALL['hang']=ride('hang',{'':o},{},PAL['coral'])
o=sh.Out(); o.cyl(np.array((.11,.0,0)),E3,.1,.62,PAL['mustard']); o.cyl(np.array((-.11,.0,0)),E3,.1,.62,PAL['mustard']); o.put('Block',(0,.36,0),E3,(.3,.06,.08),PAL['steel']); ALL['tank']=ride('tank',{'':o},{},PAL['mustard'])
o=sh.Out(); o.put('Block',(0,0,0),E3,(.42,.55,.2),PAL['plum']); o.put('Block',(0,.05,-.11),E3,(.3,.3,.04),PAL['mustard']); ALL['pack']=ride('pack',{'':o},{},PAL['plum'])
w.close(); w.save(ROOT+'map/Rides.rbxmx')
json.dump({k:[q for g in v.values() for q in g] for k,v in ALL.items()},open('/tmp/rides_parts.json','w'))
