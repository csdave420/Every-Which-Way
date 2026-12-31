"""Turns the island's height and ground-type grids into Roblox terrain (Terrain.SmoothGrid)."""
from os.path import dirname,abspath; ROOT=dirname(dirname(abspath(__file__)))+'/'
import json,base64,numpy as np,sys,time
sys.path.insert(0,__file__.rsplit('/',1)[0]); import smoothgrid as sg
D=json.load(open('/tmp/island.json')); n=D['n']; X0=D['X0']; V=D['V']; S=3.0
H=np.frombuffer(base64.b64decode(D['H']),np.float32).reshape(n,n).astype(np.float64); K=np.frombuffer(base64.b64decode(D['K']),np.uint8).reshape(n,n)
AIR,WATER,GRASS,SLATE,CONC,BRICK,SAND,WOOD,ROCK,GLACIER,SNOW,SANDSTONE,MUD,BASALT,GROUND,LAVA,ASPHALT,COBBLE,ICE,LEAFY,SALT,LIME,PAVE=range(23)
c=X0+(np.arange(n)+.5)*V; X,Z=np.meshgrid(c,c)
def noise(x,z): # smooth value noise, only for patches of darker grass and lighter rock
    rng=np.random.default_rng(7); T=rng.random((256,256)); i=np.floor(x).astype(int); j=np.floor(z).astype(int); u=x-i; v=z-j; u=u*u*(3-2*u); v=v*v*(3-2*v); g=lambda a,b:T[b%256,a%256]
    return (g(i,j)*(1-u)+g(i+1,j)*u)*(1-v)+(g(i,j+1)*(1-u)+g(i+1,j+1)*u)*v
gz,gx=np.gradient(H,V); ny=1/np.sqrt(1+gx*gx+gz*gz)
M=np.where(noise(X/70,Z/70)>.6,LEAFY,GRASS).astype(np.uint8)
for fx,fz,hx,hz in [[430,60,90,60],[560,150,70,60],[-300,520,80,110],[-560,520,60,70],[430,-260,110,70],[-180,700,90,60],[-230,-300,60,80],[620,-220,60,60]]:
    m=(abs(X-fx)<hx)&(abs(Z-fz)<hz); r=np.floor((Z if hz>hx else X)/20).astype(int)%2; M[m]=np.where(r,SANDSTONE,SALT)[m]
steep=(ny<.82)&(H>12); band=(np.floor((H+noise(X/45,Z/45)*26)/17).astype(int)%2)==1; M[steep]=np.where(band,SLATE,np.where(noise(X/22,Z/22)>.5,ROCK,BASALT))[steep]
M[(K==7)&(H>5)&(X<200)]=MUD; lake=np.hypot(X-750,Z+760); M[((K==5)|(lake<230))&(ny>.72)]=SNOW
low=(H<5)&(K!=1)&(K!=6); M[low]=np.where(K==7,MUD,SAND)[low]; deep=H<1; q=noise(X/34,Z/34); M[deep]=np.where(ny<.8,SLATE,np.where(q>.68,LEAFY,SAND))[deep]
M[K==1]=ASPHALT; M[K==2]=PAVE; M[(K==2)&(X>168)&(X<290)&(Z>30)&(Z<150)]=CONC; M[K==3]=ICE; M[K==4]=SAND; M[K==6]=COBBLE
# roads, pavements, the railway and the sports pitches are drawn as their own shapes: keep the ground a little below them
cut=np.zeros((n,n),bool); col=lambda v:(np.asarray(v)-X0)/V-.5
def dig(P): # P: corners in order
    P=np.array(P); i0,i1=int(max(0,np.floor(col(P[:,0].min())))),int(np.ceil(col(P[:,0].max())))+1; j0,j1=int(max(0,np.floor(col(P[:,1].min())))),int(np.ceil(col(P[:,1].max())))+1
    x,z=X[j0:j1,i0:i1],Z[j0:j1,i0:i1]; inn=np.ones(x.shape,bool); sg_=0; e=[]
    for a,b in zip(P,np.roll(P,-1,0)): e.append((b[0]-a[0])*(z-a[1])-(b[1]-a[1])*(x-a[0]))
    e=np.array(e); cut[j0:j1,i0:i1]|=(e>=-.02).all(0)|(e<=.02).all(0)
layer=0
for e in json.load(open('/tmp/scene.json')):
    if e['src'].startswith('world.js:301'):
        if layer<2:
            for q in e['Q']:
                v=np.array(q['v'],float).reshape(-1,3); m=v.mean(0); i,j=int(np.clip(round(col(m[0])),0,n-1)),int(np.clip(round(col(m[2])),0,n-1))
                if abs(m[1]-H[j,i])<.7: dig(v[:,[0,2]])
        layer+=1
for q in json.load(open('/tmp/map_parts.json'))['parts']:
    if q['src']=='pitch' and max(q['z'])>5 and min(q['z'])>.15:
        c_=np.array(q['p']); R_=np.array(q['R'])*np.array(q['z'])/2; ax=[R_[:,k] for k in range(3) if abs(R_[1,k])<.3*np.linalg.norm(R_[:,k])]
        if len(ax)==2: dig([(c_+a*ax[0]+b*ax[1])[[0,2]] for a,b in((1,1),(1,-1),(-1,-1),(-1,1))])
    if q['src'] in('fair.js:136','yard.js:30','archery.js:67'): # paving, laid flat
        c_=np.array(q['p']); z_=np.array(q['z']); R_=np.array(q['R']); up=(abs(R_[1])*z_).sum()/2; i,j=int(round(col(c_[0]))),int(round(col(c_[2])))
        if up<.15 and np.sort(z_)[1]>4 and abs(c_[1]+up-H[j,i])<.15:
            dig([c_[[0,2]]+z_.max()/2*np.array([np.cos(a),np.sin(a)]) for a in np.arange(24)*np.pi/12] if q['s']=='Cylinder' else [c_[[0,2]]+np.array([a*z_[0]/2,b*z_[2]/2]) for a,b in((1,1),(1,-1),(-1,-1),(-1,1))])
rim=cut.copy()
for ax_ in(0,1): rim=rim|np.roll(rim,1,ax_)|np.roll(rim,-1,ax_) # a touch lower for one step beyond, so no grass pokes through the edges
H=np.where(cut,H-.32,np.where(rim,H-.13,H)); gz,gx=np.gradient(H,V); print('dug',int(cut.sum()),'cells')
water=np.full((n,n),2.0); water[H>2.0]=-1e9
for p in D['ponds']: m=(np.hypot(X-p['x'],Z-p['z'])<p['r']+9)&(H<p['y']); water[m]=p['y']
LIFT=2.0 # Roblox draws the surface this many studs above where the numbers say (measured in Studio)
f=(H*S-LIFT)/4; g1,g0=gx*V*S/4,gz*V*S/4 # heights in voxels; change across one voxel
sub=[-.375,-.125,.125,.375]
def occ(F): return np.where(F<=.5,1-1/(1+2*F),1/(3-2*F))
chunks={}; nc=n//32; c0=int(round(X0/V/32)); t=time.time(); solid=0
def runs(m,b): # flat arrays of material and occupancy byte (255 = full)
    key=m.astype(np.int32)*256+b; cut=np.flatnonzero(np.diff(key))+1; st=np.concatenate([[0],cut]); en=np.concatenate([cut,[len(key)]]); return [(int(m[a]),None if m[a]==0 or b[a]==255 else int(b[a]),int(e-a)) for a,e in zip(st,en)]
for cj in range(nc):
    for ci in range(nc):
        s=np.s_[cj*32:cj*32+32,ci*32:ci*32+32]; h=f[s]; a=np.stack([h+g1[s]*dx+g0[s]*dz for dx in sub for dz in sub]); w=(water[s]*S-LIFT)/4; mt=M[s]
        lo=int(np.floor(min(h.min(),0)))-6; hi=int(np.ceil(max(a.max(),w.max(),0)))+1
        for cy in range(int(np.floor(-60/32)),hi//32+1):
            y=np.arange(cy*32,cy*32+32)[:,None,None]; F=np.clip(a[None]-y[:,None],0,1).mean(1); o=occ(F); b=np.clip(np.round(o*256)-1,0,255).astype(np.int32); so=F>.03; b[F>.985]=255
            d=h[None]-y; m=np.where(so,np.where(d<4,mt[None],np.where(d<9,GROUND,ROCK)),AIR); wa=(~so)&(w[None]>y); m[wa]=WATER; wf=np.clip(w[None]-y,0,1); wb=np.clip(np.round(occ(wf)*256)-1,0,255).astype(np.int32); wb=np.where(wf>.985,255,wb); bb=np.where(wa,np.broadcast_to(wb,b.shape),np.where(so,b,255)); bb[m==0]=255
            keep=y[:,0,0]>=-60; m[~keep]=AIR; bb[~keep]=255
            if not m.any(): continue
            chunks[(c0+ci,cy,c0+cj)]=runs(m.ravel(),bb.ravel()); solid+=int((m>0).sum())
E0=48 # open sea out to the horizon
for cx in range(-E0,E0):
    for cz in range(-E0,E0):
        if c0<=cx<c0+nc and c0<=cz<c0+nc: continue
        L=1024; chunks[(cx,0,cz)]=[(WATER,None,L),(AIR,None,31*L)]; chunks[(cx,-1,cz)]=[(AIR,None,20*L),(SAND,None,2*L),(WATER,None,10*L)]
b=sg.write(chunks); open(ROOT+'map/terrain.bin','wb').write(b); print(len(chunks),'chunks',len(b)//1024,'KB',solid,'voxels',round(time.time()-t),'s'); r=sg.read(b); print('reads back',len(r)==len(chunks))
np.savez_compressed('/tmp/ground.npz',H=H.astype(np.float32),M=M,X0=X0,V=V)
