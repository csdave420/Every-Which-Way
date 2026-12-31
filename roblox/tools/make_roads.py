"""What you stand on where a road, pavement or railway is drawn: long flat blocks, unseen, just under the drawn surface -> /tmp/road_parts.json"""
import json,base64,numpy as np
I=json.load(open('/tmp/island.json')); n,X0,V=I['n'],I['X0'],I['V']; H=np.frombuffer(base64.b64decode(I['H']),np.float32).reshape(n,n)
def ground(x,z):
    u,v=(np.asarray(x)-X0)/V-.5,(np.asarray(z)-X0)/V-.5; i,j=np.floor(u).astype(int),np.floor(v).astype(int); a,b=u-i,v-j
    return (H[j,i]*(1-a)+H[j,i+1]*a)*(1-b)+(H[j+1,i]*(1-a)+H[j+1,i+1]*a)*b
out=[]; T=.4 # how thick
def flat(x0,z0,x1,z1,top,mat): out.append(dict(p=[(x0+x1)/2,top-T/2,(z0+z1)/2],R=np.eye(3).tolist(),z=[x1-x0,T,z1-z0],m=mat))
def way(P,w,mat,lift,closed=False):
    P=[p for p in P]; P=P+[P[0]] if closed else P; X,Z=np.array([p[0] for p in P],float),np.array([p[2] for p in P],float); br=np.array([bool(p[3]) for p in P]); Y=np.where(br,[p[4] if p[4] is not None else 0 for p in P],ground(X,Z)); i=0; worst=0
    while i<len(P)-1:
        j=i+1
        while j+1<len(P) and np.hypot(X[j+1]-X[i],Z[j+1]-Z[i])<60 and br[j+1]==br[i]:
            k=np.arange(i+1,j+1); d=np.array([X[j+1]-X[i],Z[j+1]-Z[i]]); L=np.hypot(*d); d/=L; t=((X[k]-X[i])*d[0]+(Z[k]-Z[i])*d[1])/L; off=np.abs((X[k]-X[i])*d[1]-(Z[k]-Z[i])*d[0]); dy=np.abs(Y[k]-(Y[i]+(Y[j+1]-Y[i])*t))
            if off.max()>.16 or dy.max()>.035: break
            j+=1
        if not br[i] and not br[j]:
            a,b=np.array([X[i],Y[i],Z[i]]),np.array([X[j],Y[j],Z[j]]); f=b-a; L=np.linalg.norm(f); f/=L; r=np.cross([0,1,0],f); r/=np.linalg.norm(r); m=(a+b)/2; e=m[[0,2],None]+r[[0,2],None]*np.array([-1,1])*w*.45; e=ground(e[0],e[1]); roll=(e[1]-e[0])/(w*.9); r=r+np.array([0,1,0])*roll; r/=np.linalg.norm(r); u=np.cross(f,r); worst=max(worst,abs(roll))
            out.append(dict(p=(m+u*(lift-T/2)).tolist(),R=np.stack([r,u,f],1).tolist(),z=[w,T,L+min(.5,w*.05)],m=mat))
        i=j
    return worst
flat(-168,-168,168,168,8.12,'Pavement'); flat(168,30,290,150,8.12,'Concrete'); flat(-884,-120,-790,140,8.12,'Pavement'); flat(-916,-330,-884,330,8.14,'Asphalt')
for r in I['roads']: w=way(r['P'],r['w'],'Mud' if r['name']=='field' else 'Asphalt',.136,r['closed']); r['name']!='town' and print(r['name'],round(w,3),end='; ')
print(); way(I['prom']['P'],9,'Pavement',.136); way(I['rail']['P'],5,'Cobblestone',.132,True)
json.dump(out,open('/tmp/road_parts.json','w')); print(len(out),'blocks')
