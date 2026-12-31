"""Turns recorded shapes (boxes, cylinders, cones, balls, extrusions, faces) into Roblox parts. Units: metres."""
import numpy as np, math
def mat(m): return np.array(m,float).reshape(4,4).T
def split(M):
    A=M[:3,:3]; s=np.linalg.norm(A,axis=0); s=np.where(s<1e-9,1e-9,s); R=A/s
    if np.linalg.det(R)<0: R[:,2]*=-1
    return M[:3,3],R,s
RX=np.array([[0,-1,0],[1,0,0],[0,0,1.]]) # Roblox cylinders lie along X: X -> old Y
class Out(list):
    def put(self,shape,p,R,size,col,**k): self.append(dict(s=shape,p=[float(v) for v in p],R=[[float(v) for v in r] for r in R],z=[max(.02,float(v)) for v in size],c=int(col),**k))
    def cyl(self,p,R,r,h,col,**k):
        if r<.09: self.put('Block',p,R,(2*r*.92,h,2*r*.92),col,**k)
        else: self.put('Cylinder',p,R@np.array([[0,1,0],[1,0,0],[0,0,-1.]]).T if False else R@CY,(h,2*r,2*r),col,**k)
    def wedge(self,r,a,b,axis,w,col,**k): # right angle at r, legs to a and b, extruded w along axis
        u,v=a-r,b-r; lu,lv=np.linalg.norm(u),np.linalg.norm(v)
        if lu<.015 or lv<.015: return
        Y=v/lv; Z=-u/lu; X=np.cross(Y,Z); self.put('Wedge',(a+b)/2+axis,np.stack([X,Y,Z],1),(w,lv,lu),col,**k)
    def tri(self,a,b,c,w,col,axis=np.zeros(3),**k):
        P=[np.array(q,float) for q in (a,b,c)]; L=[np.linalg.norm(P[(i+1)%3]-P[(i+2)%3]) for i in range(3)]; i=int(np.argmax(L)); A,B,C=P[i],P[(i+1)%3],P[(i+2)%3]
        d=(C-B)/max(L[i],1e-9); t=float(np.dot(A-B,d)); F=B+d*t
        if np.linalg.norm(A-F)<.015: return
        self.wedge(F,B,A,axis,w,col,**k); self.wedge(F,C,A,axis,w,col,**k)
    def quad(self,v,w,col,**k):
        a,b,c,d=[np.array(v[i*3:i*3+3],float) for i in range(4)]; e,f=b-a,d-a; le,lf=np.linalg.norm(e),np.linalg.norm(f)
        if min(le,lf)>.01 and np.linalg.norm((a+c)-(b+d))<.04*max(le,lf)+.01 and abs(np.dot(e,f))<.03*le*lf:
            Y=np.cross(e/le,f/lf); Y/=np.linalg.norm(Y); X=e/le; Z=np.cross(X,Y); self.put('Block',(a+c)/2,np.stack([X,Y,Z],1),(le,w,lf),col,**k)
        else: self.tri(a,b,c,w,col,**k); self.tri(a,c,d,w,col,**k)
CY=np.array([[0,-1,0],[1,0,0],[0,0,1.]]) # columns: new X = old Y, new Y = -old X
def tessellate(pts): # ear clipping
    P=[(float(p[0]),float(p[1])) for p in pts]; I=list(range(len(P))); area=sum(P[i][0]*P[(i+1)%len(P)][1]-P[(i+1)%len(P)][0]*P[i][1] for i in I); I=I if area>0 else I[::-1]; T=[]
    cr=lambda a,b,c:(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
    while len(I)>3:
        for k in range(len(I)):
            a,b,c=I[k-1],I[k],I[(k+1)%len(I)]
            if cr(P[a],P[b],P[c])<=1e-9:
                if abs(cr(P[a],P[b],P[c]))<=1e-9: I.pop(k); break
                continue
            if any(cr(P[a],P[b],P[q])>=0 and cr(P[b],P[c],P[q])>=0 and cr(P[c],P[a],P[q])>=0 for q in I if q not in(a,b,c)): continue
            T.append((a,b,c)); I.pop(k); break
        else: break
    if len(I)==3: T.append(tuple(I))
    return T
def prism(o,q,M,col,**k):
    pts=q['pts']; w=q['w']; ox,oy,oz=q['o']; p0,R,s=split(M); f=lambda z,y,x=0:M[:3,:3]@np.array([ox+x,oy+y,oz+z])+p0; W=w*s[0]; ys=[p[1] for p in pts]; zs=[p[0] for p in pts]; lo=min(ys); n=len(pts); wf=[p[2] if len(p)>2 and p[2] is not None else 1 for p in pts]; W*=sum(wf)/n
    base=[i for i in range(n) if abs(ys[i]-lo)<1e-6]; top={}
    for z in sorted(set(round(z,5) for z in zs)): # height of the outline above each step along z
        hs=[]
        for i in range(n):
            a,b=pts[i],pts[(i+1)%n]; z0,z1=sorted((a[0],b[0]))
            if z0-1e-6<=z<=z1+1e-6: hs+= [a[1],b[1]] if z1-z0<1e-6 else [a[1]+(b[1]-a[1])*(z-a[0])/(b[0]-a[0])]
        top[z]=hs
    simple=len(base)>=2 and abs(min(zs[i] for i in base)-min(zs))<1e-6 and abs(max(zs[i] for i in base)-max(zs))<1e-6
    if simple:
        Z=sorted(top)
        for a,b in zip(Z,Z[1:]):
            if b-a<.004: continue
            m=1e-4*(b-a); 
            def h(z):
                r=[]
                for i in range(n):
                    p,q2=pts[i],pts[(i+1)%n]; z0,z1=sorted((p[0],q2[0]))
                    if z0<z<z1: r.append(p[1]+(q2[1]-p[1])*(z-p[0])/(q2[0]-p[0]))
                return max(r) if r else lo
            ha,hb=h(a+m),h(b-m); l=min(ha,hb)
            if l-lo>.01: o.put('Block',f((a+b)/2,(lo+l)/2),R,(W,(l-lo)*s[1],(b-a)*s[2]),col,**k)
            if abs(ha-hb)>.01:
                r,e=(b,a) if hb>ha else (a,b); o.wedge(f(r,l),f(e,l),f(r,max(ha,hb)),np.zeros(3),W,col,**k)
        return
    for a,b,c in tessellate(pts): o.tri(f(*pts[a][:2]),f(*pts[b][:2]),f(*pts[c][:2]),W,col,**k)
def convert(o,q,M,**k):
    t=q['k']; col=q['col'] if isinstance(q['col'],int) else 0xffffff
    for pre in q.get('pre',[]): M=M@mat(pre)
    if 'm' in q: M=M@mat(q['m'])
    p,R,s=split(M)
    if t=='b': o.put('Block',p,R,s,col,**k)
    elif t[0]=='c':
        seg,top=t[1:].split('_'); top=float(top); r=(s[0]+s[2])/2
        if top<.5: o.cyl(p-R[:,1]*s[1]*.22,R,r*.86,s[1]*.56,col,**k); o.cyl(p+R[:,1]*s[1]*.28,R,r*.42,s[1]*.44,col,**k)
        else: o.cyl(p,R,r*(1+top)/2,s[1],col,**k)
    elif t[0]=='k': # cones become a stack of discs
        r=(s[0]+s[2])/2; h=s[1]; m=2 if r<.35 else 3 if r<2.6 else 5
        for i in range(m): o.cyl(p+R[:,1]*h*((i+.5)/m-.5),R,r*(1-(i+.42)/m),h/m*1.01,col,**k)
    elif t[0]=='s': o.put('Ball' if max(s)/min(s)<1.12 else 'Egg',p,R,s*2 if max(s)/min(s)>=1.12 else [2*float(np.mean(s))]*3,col,**k)
    elif t=='tri': A=M[:3,:3]; v=[A@np.array(q['v'][i*3:i*3+3])+p for i in range(3)]; o.tri(*v,.05,col,**k)
    elif t=='quad': A=M[:3,:3]; v=np.concatenate([A@np.array(q['v'][i*3:i*3+3])+p for i in range(4)]); o.quad(v,.05,col,**k)
    elif t=='prism': prism(o,q,M,col,**k)
    elif t=='loft':
        for a,b in zip(q['S'],q['S'][1:]):
            L=b[0]-a[0]; hw,hh,cy=(a[1]+b[1])/2,(a[2]+b[2])/2,(a[3]+b[3])/2; c2=a[4] if len(a)>4 and a[4] is not None else col
            if abs(L)<.01: continue
            C=M[:3,:3]@np.array([0,cy,(a[0]+b[0])/2])+p
            if .8<hw/max(hh,.01)<1.25: o.put('Cylinder',C,R@np.array([[0,0,-1],[0,1,0],[1,0,0.]]),(abs(L)*s[2]*1.02,(hw+hh)*s[1],(hw+hh)*s[0]),c2,**k)
            else: o.put('Block',C,R,(2*hw*s[0]*.94,2*hh*s[1]*.94,abs(L)*s[2]*1.02),c2,**k)
    elif t.startswith('raw:'):
        b=q['bb']; A=M[:3,:3]; lo,hi=np.array(b[:3]),np.array(b[3:]); C=A@((lo+hi)/2)+p; d=(hi-lo)*s
        e=sorted(d)
        if e[0]<.25*e[1] and e[1]>.93*e[2]: # a tire or hoop: a ring of short blocks
            i=int(np.argmin(d)); u,v=[j for j in range(3) if j!=i]; n=12 if e[2]<1 else 16; r=e[2]/2-e[0]/2; L=2*r*math.tan(math.pi/n)*1.08
            for j in range(n):
                a=j*2*math.pi/n; A2=np.zeros(3); A2[u],A2[v]=math.cos(a),math.sin(a); T=np.zeros(3); T[u],T[v]=-math.sin(a),math.cos(a); X=np.zeros(3); X[i]=1; Q2=np.stack([X,A2,np.cross(X,A2)],1); o.put('Block',C+R@(A2*r),R@Q2,(e[0],e[0]*1.15,L),col,**k)
        else: o.put('Block',C,R,d,col,**k)
