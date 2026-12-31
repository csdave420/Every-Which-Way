"""The web island's exact ground, kinds of ground and solid things, packed small. Reads /tmp/land.json from the web game."""
import json,base64,struct,sys,numpy as np
d=json.load(open('/tmp/land.json')); out=sys.argv[1]
h=np.round(np.array(d['H'])*100).astype(int).reshape(321,321)
b=bytearray(); prev=np.zeros(321,int)
for j in range(321):
    last=0
    for i in range(321):
        v=int(h[j,i]); guess=last+int(prev[i])-(int(prev[i-1]) if i else 0); e=v-guess; last=v; z=e*2 if e>=0 else -e*2-1
        if i==0: pass
        while z>=128: b.append(z&127|128); z>>=7
        b.append(z)
    prev=h[j]
H=base64.b64encode(bytes(b)).decode()
K=np.frombuffer(base64.b64decode(d['K']),np.uint8); ch=np.concatenate([[0],np.flatnonzero(np.diff(K))+1,[len(K)]]); kb=bytearray()
for a,e in zip(ch[:-1],ch[1:]):
    n=int(e-a); k=int(K[a])
    while n>0: m=min(n,8191); kb+=struct.pack('<H',k<<13|m); n-=m
Kb=base64.b64encode(bytes(kb)).decode()
sb=bytearray(); f=lambda v,s=100: max(-32768,min(32767,int(round((v or 0)*s))))
for q in d['S']:
    flag=q['t']|((q['k']+1 if q.get('k') is not None else 0)<<2)|((2 if q.get('tree') else 1 if q.get('tree') is not None else 0)<<6)
    yaw=0 if q.get('c') is None else np.arctan2(q['s'],q['c'])
    a,c=(q['hx'],q['hz']) if q['t']!=1 else (q['r'],q.get('base') or 0)
    sb+=struct.pack('<Bhhhhhhhh',flag,f(q['x'],18),f(q['z'],18),f(a),f(c),f(q['y0']),f(q['y1']),f(yaw,10000),f((q.get('h') or 0) if q['t']==2 else 0)); sb+=struct.pack('<H',int(round((q.get('pow') or 1)*1000)))
Sb=base64.b64encode(bytes(sb)).decode(); print(len(H),len(Kb),len(Sb),len(d['S']))
def lines(s,n=180): return '\n'.join('\t.. "'+s[i:i+n]+'"' if i else '\t"'+s[i:i+n]+'"' for i in range(0,len(s),n))
def js(v): return json.dumps(v)
def lua(v):
    if isinstance(v,dict): return '{ '+', '.join((k if k.isidentifier() and k not in ('repeat','end','and','or','not','then','local','function','until','elseif','nil','true','false','do','if','in','for','while','return','break','else') else '["%s"]'%k)+' = '+lua(x) for k,x in v.items())+' }'
    if isinstance(v,list): return '{ [0] = '+', '.join(lua(x) for x in v)+' }' if v else '{}'
    if isinstance(v,str): return json.dumps(v,ensure_ascii=False)
    if isinstance(v,bool): return str(v).lower()
    if v is None: return 'nil'
    return ('%.4f'%v).rstrip('0').rstrip('.') if isinstance(v,float) else str(v)
open(out+'/LandHeights.luau','w').write('--!strict\n-- Ground heights, 10 m apart, packed by tools/make_land.py.\nreturn "'+H+'"\n')
open(out+'/LandKinds.luau','w').write('--!strict\n-- Kinds of ground and solid things, packed by tools/make_land.py.\nreturn {\n\tkinds = "'+Kb+'",\n\tsolids = "'+Sb+'",\n\tn = '+str(len(d['S']))+',\n}\n')
I=json.load(open('/tmp/island.json')); P=I['places']; W={k:P[k] for k in ('MT','LAKE','FIELD','STRIP','SUMMIT','SKI','COURSE','MINI','CLUB','RANGE','WILD','GORGE','FUN','PARK','DIRT','YARD','TOWER','BAY','stations','crossings','thermals','targets') if k in P}

P0=I['rail']['P']; L0=I['rail']['len']; n0=len(P0)
for st in W['stations']: # the middle of the track beside each platform
    f=st['s']/L0*n0; i0=int(f)%n0; t=f-int(f); a,b=P0[i0],P0[(i0+1)%n0]; st['px']=a[0]+(b[0]-a[0])*t; st['pz']=a[2]+(b[2]-a[2])*t
W['crossings']=[{k:v for k,v in q.items() if k!='arms'} for q in W['crossings']] # their barriers are built by the train's own code
W['holes']=d['holes']; W['ponds']=d['ponds']; W['HALF']=1600
open(out+'/LandPlaces.luau','w').write('-- Named places, written by tools/make_land.py. Lists count from 0, as in the web game.\nreturn {\n'+''.join('\t'+k+' = '+lua(v)+',\n' for k,v in W.items())+'}\n')
