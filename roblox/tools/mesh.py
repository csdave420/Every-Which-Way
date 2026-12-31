"""The web game's shapes as triangles, with the ink outline built in: a slightly bigger copy of each shape, turned
inside out, so only its far side shows round the edge. Units: metres."""
import numpy as np, math, json, struct
from shapes import mat, split, tessellate
INK=0x2a1e3d
def _box():
    F=[]; V=[]
    for ax in range(3):
        for s in(-.5,.5):
            u,v=(ax+1)%3,(ax+2)%3; q=[]
            for a,b in((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5)):
                p=[0,0,0]; p[ax]=s; p[u]=a; p[v]=b; q.append(p)
            if s<0: q=q[::-1]
            F+=[[q[0],q[1],q[2]],[q[0],q[2],q[3]]]
    return np.array(F,float)
def _cyl(seg,top,bottom=1.0,caps=True):
    A=[(math.sin(i/seg*2*math.pi),math.cos(i/seg*2*math.pi)) for i in range(seg+1)]; T=[]
    for (x0,z0),(x1,z1) in zip(A,A[1:]):
        a=[x0*top,.5,z0*top]; b=[x0*bottom,-.5,z0*bottom]; c=[x1*bottom,-.5,z1*bottom]; d=[x1*top,.5,z1*top]
        T.append([a,b,c]); 
        if top>1e-6: T+= [[a,c,d],[[0,.5,0],a,d]]
        T.append([[0,-.5,0],c,b])
    return np.array(T,float)
def _ico(f): # split each edge of the 20-sided ball into f
    t=(1+math.sqrt(5))/2; V=np.array([[-1,t,0],[1,t,0],[-1,-t,0],[1,-t,0],[0,-1,t],[0,1,t],[0,-1,-t],[0,1,-t],[t,0,-1],[t,0,1],[-t,0,-1],[-t,0,1]],float); V/=np.linalg.norm(V[0])
    I=[[0,11,5],[0,5,1],[0,1,7],[0,7,10],[0,10,11],[1,5,9],[5,11,4],[11,10,2],[10,7,6],[7,1,8],[3,9,4],[3,4,2],[3,2,6],[3,6,8],[3,8,9],[4,9,5],[2,4,11],[6,2,10],[8,6,7],[9,8,1]]; T=V[np.array(I)]
    O=[]
    for i in range(f):
        for j in range(f-i):
            P=lambda u,v:(T[:,0]*(f-u-v)+T[:,1]*u+T[:,2]*v)/f
            O.append(np.stack([P(i,j),P(i+1,j),P(i,j+1)],1))
            if i+j<f-1: O.append(np.stack([P(i+1,j),P(i+1,j+1),P(i,j+1)],1))
    T=np.concatenate(O); T/=np.linalg.norm(T,axis=2,keepdims=True)
    return T
U={}
def unit(k):
    if k not in U:
        if k=='b': U[k]=_box()
        elif k[0]=='c': seg,top=k[1:].split('_'); U[k]=_cyl(int(seg),float(top))
        elif k[0]=='k': U[k]=_cyl(int(k[1:]),0)
        elif k[0]=='s': U[k]=_ico(int(k[1:])+1)
    return U[k]
def torus(R,r,axis,n=14,m=5):
    T=[]; P=lambda i,j:((R+r*math.cos(j/m*2*math.pi))*math.cos(i/n*2*math.pi),(R+r*math.cos(j/m*2*math.pi))*math.sin(i/n*2*math.pi),r*math.sin(j/m*2*math.pi))
    for i in range(n):
        for j in range(m): a,b,c,d=P(i,j),P(i+1,j),P(i+1,j+1),P(i,j+1); T+=[[a,b,c],[a,c,d]]
    T=np.array(T); o={0:(2,0,1),1:(1,2,0),2:(0,1,2)}[axis]; return T[:,:,o]
def swell(T,t): # push every corner out along the average of the faces that meet there
    n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); l=np.linalg.norm(n,axis=1,keepdims=True); n=n/np.where(l<1e-12,1,l); K={}
    key=np.round(T/1e-4).astype(int)
    for i in range(len(T)):
        for j in range(3): K.setdefault(tuple(key[i,j]),[]).append(n[i])
    O=T.copy()
    for i in range(len(T)):
        for j in range(3):
            L=np.unique(np.round(K[tuple(key[i,j])],2),axis=0); a=L.sum(0); q=np.linalg.norm(a)
            if q>1e-6: a/=q; O[i,j]+=a*t/max(.45,float(np.mean(L@a)))
    return O
class Mesh:
    def __init__(s): s.T=[]; s.K=[]
    def add(s,T,key):
        if len(T): s.T.append(np.asarray(T,float)); s.K+= [key]*len(T) if not isinstance(key,list) else key
    def tris(s): return np.concatenate(s.T) if s.T else np.zeros((0,3,3))
    def n(s): return sum(map(len,s.T))
def shape(q,M):
    """-> triangles in the world, and the outline's triangles (None for flat things)"""
    t=q['k']
    for pre in q.get('pre',[]): M=M@mat(pre)
    if 'm' in q: M=M@mat(q['m'])
    A,p=M[:3,:3],M[:3,3]; s=np.linalg.norm(A,axis=0); flip=np.linalg.det(A)<0
    W=lambda T:(T@A.T+p)[:,::-1] if flip else T@A.T+p
    C=[]; line=None
    if t in('tri','quad'):
        v=np.array(q['v'],float).reshape(-1,3); T=W(np.array([[v[0],v[1],v[2]]]+([[v[0],v[2],v[3]]] if t=='quad' else []))); return T,None,None
    size=None
    if t[0] in'bcks' and not t.startswith('raw'):
        u=unit(t); T=W(u); half=np.array([.5,.5,.5]) if t=='b' else np.array([1,.5,1]) if t[0] in'ck' else np.ones(3); d=np.sort(2*half*s); w=thick(d)
        if w: g=(half*s+w*(1.25 if t[0]=='k' else 1))/(half*s); L=W(u*g)[:,::-1]
        else: L=None
        return T,L,(t,M,s,w)
    if t=='prism':
        pts=q['pts']; w=q['w']; ox,oy,oz=q['o']; n=len(pts); wf=[(P[2] if len(P)>2 and P[2] is not None else 1) for P in pts]
        L=[[ox+w/2*k,oy+P[1],oz+P[0]] for P,k in zip(pts,wf)]; R=[[ox-w/2*k,oy+P[1],oz+P[0]] for P,k in zip(pts,wf)]; T=[]; ar=sum(pts[i][0]*pts[(i+1)%n][1]-pts[(i+1)%n][0]*pts[i][1] for i in range(n)); f=ar<0
        for i in range(n):
            j=(i+1)%n; a=[L[i],R[i],R[j],L[j]] if f else [L[j],R[j],R[i],L[i]]; T+=[[a[0],a[1],a[2]],[a[0],a[2],a[3]]]
        for a,b,c in tessellate(pts):
            area=(pts[b][0]-pts[a][0])*(pts[c][1]-pts[a][1])-(pts[c][0]-pts[a][0])*(pts[b][1]-pts[a][1])
            T+= [[L[a],L[b],L[c]],[R[a],R[c],R[b]]] if area<0 else [[L[a],L[c],L[b]],[R[a],R[b],R[c]]]
        T=np.array(T,float)
    elif t=='loft':
        S=q['S']; seg=12; T=[]; C=[]; ring=lambda z:[[math.cos(i/seg*2*math.pi)*z[1],z[3]+math.sin(i/seg*2*math.pi)*z[2],z[0]] for i in range(seg)]
        for a,b in zip(S,S[1:]):
            ra,rb=ring(a),ring(b); c=a[4] if len(a)>4 and a[4] is not None else q['col']
            for i in range(seg): j=(i+1)%seg; T+=[[ra[i],ra[j],rb[i]],[rb[i],ra[j],rb[j]]]; C+=[c,c]
        for z,f in((S[0],1),(S[-1],0)):
            r=ring(z); m=[0,z[3],z[0]]; c=z[4] if len(z)>4 and z[4] is not None else q['col']
            for i in range(seg): j=(i+1)%seg; T.append([m,r[j],r[i]] if f else [m,r[i],r[j]]); C.append(c)
        T=np.array(T,float)
    else: # tyres and hoops
        b=q['bb']; lo,hi=np.array(b[:3],float),np.array(b[3:],float); d=hi-lo; e=np.sort(d); i=int(np.argmin(d))
        if e[0]<.25*e[1] and e[1]>.93*e[2] and e[0]>1e-3: T=torus(e[2]/2-e[0]/2,e[0]/2,i,20 if e[2]>.6 else 14)+(lo+hi)/2
        elif e[0]<=1e-3: return np.zeros((0,3,3)),None,None
        else: T=unit('b')*d+(lo+hi)/2
    T=W(T); d=np.sort((T.reshape(-1,3).max(0)-T.reshape(-1,3).min(0))); w=thick(d); L=swell(T,w)[:,::-1] if w else None
    return T,L,([x for x in C] if C else None)
SCALE=[1.0]
def thick(d): # how wide the line is, from the shape's middle dimension
    if d[1]<.03: return 0
    return float(min(np.clip(.014+.012*d[1],.016,.1)*SCALE[0],.35*d[0]+.012))
def edges(M,s,w): # lines down the corners of anything big and square, where two sides you can see meet
    A=M[:3,:3]/s; p=M[:3,3]; h=s/2; T=[]; u=unit('b')
    def rod(c,ax):
        d=np.array([w,w,w])*1.1; d[ax]=s[ax]+w; T.append((u*d+c)@A.T+p)
    for x in(-1,1):
        for z in(-1,1): rod(np.array([x*h[0],0,z*h[2]]),1)
    for x in(-1,1): rod(np.array([x*h[0],h[1],0]),2)
    for z in(-1,1): rod(np.array([0,h[1],z*h[2]]),0)
    return np.concatenate(T)

class Glb:
    """A .glb with one node for each mesh. `mats` is a list of (name, png bytes)."""
    def __init__(s,mats,clear=()): s.clear=clear; s.b=bytearray(); s.v=[]; s.a=[]; s.nodes=[]; s.meshes=[]; s.mats=mats
    def view(s,raw,target=None):
        while len(s.b)%4: s.b.append(0)
        s.v.append(dict(buffer=0,byteOffset=len(s.b),byteLength=len(raw),**({'target':target} if target else {}))); s.b+=raw; return len(s.v)-1
    def acc(s,arr,typ,ct,target,mm=False):
        v=s.view(arr.tobytes(),target); d=dict(bufferView=v,componentType=ct,count=len(arr) if typ!='SCALAR' else arr.size,type=typ)
        if mm: d['min']=[float(x) for x in arr.min(0)]; d['max']=[float(x) for x in arr.max(0)]
        s.a.append(d); return len(s.a)-1
    def add(s,name,T,uv,mat=None,scale=3.0,at=(0,0,0),smooth=False):
        n=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]); l=np.linalg.norm(n,axis=1,keepdims=True); n=n/np.where(l<1e-12,1,l); Q=T.reshape(-1,3); mid=(Q.min(0)+Q.max(0))/2
        P=((Q-mid)*scale).astype('<f4'); N=(np.repeat(n,3,0) if not smooth else Q/np.linalg.norm(Q,axis=1,keepdims=True)*smooth).astype('<f4'); UV=(np.repeat(uv,3,0) if uv.ndim==2 else uv.reshape(-1,2)).astype('<f4')
        key=np.concatenate([np.round(P*2000).astype(np.int64),np.round(N*500).astype(np.int64),np.round(UV*8192).astype(np.int64)],1); _,i,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); inv=inv.reshape(-1)
        P,N,UV=P[i],N[i],UV[i]; s.meshes.append(dict(name=name,primitives=[dict(attributes=dict(POSITION=s.acc(P,'VEC3',5126,34962,True),NORMAL=s.acc(N,'VEC3',5126,34962),TEXCOORD_0=s.acc(UV,'VEC2',5126,34962)),indices=s.acc(inv.astype('<u2') if len(i)<65535 else inv.astype('<u4'),'SCALAR',5123 if len(i)<65535 else 5125,34963),**({} if mat is None else {'material':mat}))])); s.nodes.append(dict(name=name,mesh=len(s.meshes)-1,translation=[float(v) for v in (mid+np.array(at))*scale]))
    def save(s,path):
        im=[dict(name=n,mimeType='image/png',bufferView=s.view(png)) for n,png in s.mats]
        while len(s.b)%4: s.b.append(0)
        J=dict(asset=dict(version='2.0',generator='Everything Alpha'),scene=0,scenes=[dict(nodes=list(range(len(s.nodes))))],nodes=s.nodes,meshes=s.meshes,accessors=s.a,bufferViews=s.v,buffers=[dict(byteLength=len(s.b))],**(dict(images=im,samplers=[dict(magFilter=9728,minFilter=9728)],textures=[dict(source=i,sampler=0) for i in range(len(im))],
          materials=[dict(name=n,pbrMetallicRoughness=dict(baseColorTexture=dict(index=i),metallicFactor=0,roughnessFactor=1),**({'alphaMode':'BLEND'} if n.startswith(s.clear) else {})) for i,(n,_) in enumerate(s.mats)]) if im else {}))
        j=json.dumps(J,separators=(',',':')).encode(); j+=b' '*(-len(j)%4)
        with open(path,'wb') as f: f.write(struct.pack('<III',0x46546C67,2,12+8+len(j)+8+len(s.b))+struct.pack('<II',len(j),0x4E4F534A)+j+struct.pack('<II',len(s.b),0x004E4942)+bytes(s.b))
